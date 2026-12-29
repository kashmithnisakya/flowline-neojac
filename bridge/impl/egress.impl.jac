impl split_address(text: str) -> Asked {
    parts = urlsplit("//" + text);
    if (
        not parts.hostname
        or parts.port is None
        or parts.username
        or parts.path
        or parts.query
        or parts.fragment
        or "#" in text
        or "?" in text
    ) {
        raise ValueError(text);
    }
    return Asked(host=parts.hostname.rstrip("."), port=parts.port);
}

impl wanted(line: bytes) -> Asked {
    try {
        (method, target, version) = line.decode("ascii").split(" ");
        if method == "CONNECT" {
            return split_address(target);
        }
        url = urlsplit(target);
        if url.scheme != "http" or not url.hostname or url.username {
            raise ValueError(target);
        }
        path = (url.path or "/") + ("?" + url.query if url.query else "");
        return Asked(
            host=url.hostname.rstrip("."),
            port=url.port or 80,
            line=f"{method} {path} {version}".encode("ascii"),
        );
    } except ValueError {
        raise Refused("400 Bad Request");
    }
}

impl is_public(address: str) -> bool {
    return ipaddress.ip_address(address.split("%")[0]).is_global;
}

impl presented_key(headers: bytes) -> str {
    for row in headers.split(b"\r\n") {
        (name, _, value) = row.partition(b":");
        if name.strip().lower() != b"proxy-authorization" {
            continue;
        }
        (kind, _, packed) = value.strip().partition(b" ");
        if kind.lower() != b"basic" {
            return "";
        }
        try {
            return base64.b64decode(packed.strip(), validate=True).decode(
                "utf-8"
            ).partition(":")[2];
        } except ValueError {
            return "";
        }
    }
    return "";
}

impl key_problem(digest: str, presented: str) -> str {
    if not presented {
        return NO_KEY;
    }
    if not hmac.compare_digest(hashlib.sha256(presented.encode()).hexdigest(), digest) {
        return "403 Forbidden";
    }
    return "";
}

impl one_request(headers: bytes) -> bytes {
    kept = [
        h
        for h in headers.split(b"\r\n")
        if h and not h.lower().startswith(DROPPED)
    ];
    return b"\r\n".join([*kept, b"Connection: close", b"", b""]);
}

impl pipe(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
    try {
        while True {
            data = await reader.read(65536);
            if not data {
                break;
            }
            writer.write(data);
            await writer.drain();
        }
        if writer.can_write_eof() {
            writer.write_eof();
        }
    } except OSError {
        writer.close();
    }
}

impl Egress.look_up(host: str, port: int) -> list[str] {
    found = await asyncio.get_running_loop().getaddrinfo(host, port, type=1);
    return [str(e[4][0]) for e in found];
}

impl Egress.connect(
    to: Asked, presented: str = ""
) -> tuple[asyncio.StreamReader, asyncio.StreamWriter] {
    mine = split_address(self.flowline);
    is_own = (to.host, to.port) == (mine.host, mine.port);
    named = False;
    digest = "";
    for other in self.others {
        (address, _, needs) = other.partition("#");
        a = split_address(address);
        if (a.host, a.port) == (to.host, to.port) {
            (named, digest) = (True, needs);
        }
    }
    if not is_own and not named {
        raise Refused("403 Forbidden");
    }
    problem = key_problem(digest, presented) if digest and not is_own else "";
    if problem {
        raise Refused(problem);
    }
    addresses: list[str] = [];
    try {
        addresses = await self.look_up(to.host, to.port);
    } except OSError {
        raise Refused("502 Bad Gateway");
    }
    if not is_own {
        addresses = [a for a in addresses if is_public(a)];
        if not addresses {
            raise Refused("403 Forbidden");
        }
    }
    for address in addresses {
        try {
            return await asyncio.wait_for(
                asyncio.open_connection(address, to.port), CONNECT_SECONDS
            );
        } except OSError {
            continue;
        }
    }
    raise Refused("502 Bad Gateway");
}

impl Egress.serve(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
    named = "?";
    out: asyncio.StreamWriter | None = None;
    try {
        head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), HEAD_SECONDS);
        (first, _, rest) = head.partition(b"\r\n");
        to = wanted(first);
        named = f"{to.host}:{to.port}";
        (back, out) = await self.connect(to, presented_key(rest));
        if to.line {
            out.write(to.line + b"\r\n" + one_request(rest));
        } else {
            writer.write(b"HTTP/1.1 200 Connection Established\r\n\r\n");
        }
        await asyncio.gather(pipe(reader, out), pipe(back, writer));
    } except Refused as why {
        print(f"refused {ascii(named)[:200]}: {why}", flush=True);
        asks = 'Proxy-Authenticate: Basic realm="flowline"\r\n'
            if str(why) == NO_KEY
            else "";
        writer.write(
            f"HTTP/1.1 {why}\r\n"
            f"{asks}Content-Length: 0\r\n"
            f"Connection: close\r\n"
            f"\r\n".encode(),
        );
    } except asyncio.LimitOverrunError {
        writer.write(
            b"HTTP/1.1 431 Request Header Fields Too Large\r\nConnection: close\r\n\r\n"
        );
    } except (OSError, asyncio.IncompleteReadError) {
        named = "";
    } finally {
        writer.close();
        if out is not None {
            out.close();
        }
    }
}

impl listen(flowline: str, others: list[str]) {
    door = Egress(flowline=flowline, others=others);
    server = await asyncio.start_server(door.serve, "0.0.0.0", EGRESS_PORT);
    await server.serve_forever();
}

impl keep_door(flowline: str, others: list[str]) -> int {
    split_address(flowline);
    for other in others {
        (address, _, digest) = other.partition("#");
        split_address(address);
        if digest and (len(digest) != 64 or digest.strip("0123456789abcdef")) {
            raise ValueError(other);
        }
    }
    asyncio.run(listen(flowline, others));
    return 0;
}
