glob NAMES: dict[str, list[str]] = {
    "flowline.test": ["127.0.0.1"],
    "public.test": ["93.184.216.34"],
    "inside.test": ["10.0.0.7", "::ffff:169.254.169.254"],
};

obj Rig(Egress) {
    async def look_up(host: str, port: int) -> list[str] {
        if host not in NAMES {
            raise OSError(host);
        }
        return NAMES[host];
    }
}

obj Site {
    has seen: list[bytes] = [];

    async def answer(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
        self.seen.append(await reader.readuntil(b"\r\n\r\n"));
        writer.write(b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nhi");
        await writer.drain();
        writer.close();
    }
}

def is_refused(line: bytes) -> bool {
    try {
        wanted(line);
    } except Refused {
        return True;
    }
    return False;
}

def is_address(text: str) -> bool {
    try {
        split_address(text);
    } except ValueError {
        return False;
    }
    return True;
}

async def say(text: str) -> tuple[str, list[bytes]] {
    behind = Site();
    site = await asyncio.start_server(behind.answer, "127.0.0.1", 0);
    port = str(site.sockets[0].getsockname()[1]);
    rig = Rig(
        flowline="flowline.test:" + port,
        others=[
            "public.test:443",
            "inside.test:443",
            "gone.test:443",
            "gone.test:444#" + hashlib.sha256(b"right-key").hexdigest(),
        ],
    );
    proxy = await asyncio.start_server(rig.serve, "127.0.0.1", 0);
    (reader, writer) = await asyncio.open_connection(
        "127.0.0.1", proxy.sockets[0].getsockname()[1]
    );
    writer.write(text.replace("PORT", port).encode());
    got = await asyncio.wait_for(reader.read(), 5.0);
    writer.close();
    proxy.close();
    site.close();
    return (got.decode(), behind.seen);
}

test "an address is a name and a port" {
    for text in ["GitHub.com:443", "github.com.:443"] {
        got = split_address(text);
        assert (got.host, got.port) == ("github.com", 443), text;
    }
    for bad in [
        "github.com",
        "a@github.com:443",
        "github.com:443/x",
        ":443",
        "github.com:x",
        "",
        "github.com:443#x",
        "github.com:443?x",
    ] {
        assert not is_address(bad), bad;
    }
}

test "a request line names where it goes" {
    tunnel = wanted(b"CONNECT a.test:443 HTTP/1.1");
    assert (tunnel.host, tunnel.port, tunnel.line) == ("a.test", 443, b"");
    plain = wanted(b"POST http://a.test:81/x?y=1 HTTP/1.1");
    assert (plain.host, plain.port, plain.line)
        == ("a.test", 81, b"POST /x?y=1 HTTP/1.1");
    for bad in [
        b"GET / HTTP/1.1",
        b"GET https://a.test/ HTTP/1.1",
        b"GET http://u:p@a.test/ HTTP/1.1",
        b"CONNECT a.test HTTP/1.1",
        b"nonsense",
        b"CONNECT \xff:443 HTTP/1.1",
    ] {
        assert is_refused(bad), str(bad);
    }
}

test "a private address is not public" {
    for ip in ["93.184.216.34", "2606:4700::1111"] {
        assert is_public(ip), ip;
    }
    for ip in [
        "127.0.0.1",
        "10.1.2.3",
        "192.168.0.1",
        "172.17.0.1",
        "169.254.169.254",
        "100.64.0.1",
        "0.0.0.0",
        "::1",
        "fe80::1%eth0",
        "fd00::1",
        "::ffff:10.0.0.1",
    ] {
        assert not is_public(ip), ip;
    }
}

test "a plain request is made to close, without the proxy's own headers" {
    sent = one_request(
        b"Host: a\r\nProxy-Authorization: x\r\nConnection: keep-alive\r\n\r\n"
    );
    assert sent == b"Host: a\r\nConnection: close\r\n\r\n";
}

test "Flowline is reached at a private address" {
    (got, seen) = asyncio.run(
        say("GET http://flowline.test:PORT/x HTTP/1.1\r\nHost: f\r\n\r\n")
    );
    assert got.endswith("hi"), got;
    assert seen == [b"GET /x HTTP/1.1\r\nHost: f\r\nConnection: close\r\n\r\n"];
}

test "a tunnel carries both ways" {
    (got, _) = asyncio.run(
        say("CONNECT flowline.test:PORT HTTP/1.1\r\n\r\nGET /y HTTP/1.1\r\n\r\n")
    );
    assert "200 Connection Established" in got and got.endswith("hi"), got;
}

test "everything else is refused, and nothing is reached" {
    for (asked, status) in [
        ("other.test:443", "403"),
        ("public.test:80", "403"),
        ("127.0.0.1:PORT", "403"),
        ("inside.test:443", "403"),
        ("gone.test:443", "502"),
        ("nonsense", "400"),
    ] {
        (got, seen) = asyncio.run(say("CONNECT " + asked + " HTTP/1.1\r\n\r\n"));
        assert got.startswith("HTTP/1.1 " + status + " ") and not seen, asked
            + " "
            + got;
    }
}

def basic(user: str, key: str) -> str {
    return "Proxy-Authorization: Basic "
        + base64.b64encode((user + ":" + key).encode()).decode();
}

test "an address given with a key's digest needs that key" {
    for (sent, status) in [
        ("", "407"),
        (basic("flowline", "wrong-key") + "\r\n", "403"),
        ("Proxy-Authorization: Bearer right-key\r\n", "407"),
        (basic("flowline", "right-key") + "\r\n", "502"),
    ] {
        (got, seen) = asyncio.run(
            say("CONNECT gone.test:444 HTTP/1.1\r\n" + sent + "\r\n")
        );
        assert got.startswith("HTTP/1.1 " + status + " ") and not seen, sent
            + " "
            + got;
        assert ("Proxy-Authenticate: Basic" in got) == (status == "407"), got;
    }
}

test "a key is read from the proxy's own header alone" {
    assert presented_key(b"Host: a\r\n" + basic("u", "k:2").encode()) == "k:2";
    for bad in [
        b"Host: a",
        b"Proxy-Authorization: Basic !!",
        b"Proxy-Authorization: Digest x",
    ] {
        assert presented_key(bad) == "", str(bad);
    }
    assert key_problem(hashlib.sha256(b"k").hexdigest(), "k") == "";
}

test "the door refuses a digest that is not one" {
    for bad in ["public.test:443#abc", "public.test:443#" + "G" * 64] {
        raised = False;
        try {
            keep_door("flowline.test:80", [bad]);
        } except ValueError {
            raised = True;
        }
        assert raised, bad;
    }
}
