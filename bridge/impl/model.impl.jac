impl made_stand_in -> str {
    return STAND_IN + os.urandom(24).hex();
}

impl presented(rows: list[bytes]) -> str {
    for row in rows {
        (name, _, value) = row.partition(b":");
        named = name.strip().lower();
        given = value.strip().decode("utf-8", "replace");
        if named == b"x-api-key" {
            return given;
        }
        if named == b"authorization" and given.lower().startswith("bearer ") {
            return given[7:].strip();
        }
    }
    return "";
}

impl passed_on(rows: list[bytes]) -> list[bytes] {
    return [row for row in rows if row and not row.lower().startswith(NOT_SENT)];
}

impl answer(status: str) -> bytes {
    return f"HTTP/1.1 {status}\r\n"
        f"Content-Length: 0\r\n"
        f"Connection: close\r\n"
        f"\r\n".encode();
}

impl made_door(lend: dict[str, any], proxy_key: str) -> Door {
    proxy = os.environ.get("HTTPS_PROXY") or os.environ.get("https_proxy") or "";
    return Door(
        to=str(lend["to"]),
        key=str(lend["key"]),
        header=str(lend.get("header") or "x-api-key"),
        stand_in=str(lend["stand_in"]),
        proxy=proxy,
        proxy_key=proxy_key,
    );
}

impl Door.open -> str {
    self.server = await asyncio.start_server(self.serve, DOOR_HOST, 0);
    port = int(self.server.sockets[0].getsockname()[1]);
    self.url = "http://" + DOOR_HOST + ":" + str(port);
    return self.url;
}

impl Door.reach -> tuple[asyncio.StreamReader, asyncio.StreamWriter] {
    to = urlsplit(self.to);
    host = str(to.hostname);
    port = to.port or (443 if to.scheme == "https" else 80);
    tls = ssl.create_default_context() if to.scheme == "https" else None;
    if not self.proxy {
        return await asyncio.wait_for(
            asyncio.open_connection(
                host, port, ssl=tls, server_hostname=host if tls else None
            ),
            DOOR_CONNECT_SECONDS,
        );
    }
    p = urlsplit(self.proxy);
    (back, out) = await asyncio.wait_for(
        asyncio.open_connection(p.hostname, p.port or 80), DOOR_CONNECT_SECONDS
    );
    login = base64.b64encode((PROXY_USER + ":" + self.proxy_key).encode()).decode();
    out.write(
        (
            f"CONNECT {host}:{port} HTTP/1.1\r\nHost: {host}:{port}\r\n"
            + f"Proxy-Authorization: Basic {login}\r\n\r\n"
        ).encode(),
    );
    said = await asyncio.wait_for(back.readuntil(b"\r\n\r\n"), DOOR_CONNECT_SECONDS);
    if said.split(b" ")[1:2] != [b"200"] {
        out.close();
        raise ConnectionRefusedError(said.split(b"\r\n")[0].decode("ascii", "replace"));
    }
    if tls is not None {
        await out.start_tls(tls, server_hostname=host);
    }
    return (back, out);
}

impl Door.serve(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
    out: asyncio.StreamWriter | None = None;
    try {
        head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), DOOR_HEAD_SECONDS);
        rows = head[:-4].split(b"\r\n");
        (method, target, _) = rows[0].decode("ascii").split(" ");
        to = urlsplit(self.to);
        if not target.startswith(to.path.rstrip("/") + "/") {
            print(
                f"bridge: the model's door refused {ascii(target)[:200]}",
                file=sys.stderr,
            );
            writer.write(answer("403 Forbidden"));
            return;
        }
        if not hmac.compare_digest(
            presented(rows[1:]).encode(), self.stand_in.encode()
        ) {
            writer.write(answer("401 Unauthorized"));
            return;
        }
        back: asyncio.StreamReader | None = None;
        try {
            (back, out) = await self.reach();
        } except (OSError, ValueError) as why {
            print(
                f"bridge: the model could not be reached: {type(why).__name__}",
                file=sys.stderr,
            );
            writer.write(answer("502 Bad Gateway"));
            return;
        }
        sent = [
            f"{method} {target} HTTP/1.1".encode("ascii"),
            b"Host: " + str(to.netloc).encode("ascii"),
            self.header.encode("ascii") + b": " + self.key.encode("utf-8"),
            *passed_on(rows[1:]),
            b"Connection: close",
            b"",
            b"",
        ];
        out.write(b"\r\n".join(sent));
        await asyncio.gather(pipe(reader, out), pipe(back, writer));
    } except (ValueError, UnicodeError) {
        writer.write(answer("400 Bad Request"));
    } except asyncio.LimitOverrunError {
        writer.write(answer("431 Request Header Fields Too Large"));
    } except (OSError, asyncio.IncompleteReadError) {} finally {
        writer.close();
        if out is not None {
            out.close();
        }
    }
}

impl Door.close {
    if self.server is not None {
        self.server.close();
    }
}
