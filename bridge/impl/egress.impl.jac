impl split_address(text: str) -> Asked {
    parts = urlsplit("//" + text);
    if not parts.hostname or parts.port is None or parts.username or parts.path {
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

impl one_request(headers: bytes) -> bytes {
    kept = [h for h in headers.split(b"\r\n") if h and not h.lower().startswith(DROPPED)];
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

impl Egress.connect(to: Asked) -> tuple[asyncio.StreamReader, asyncio.StreamWriter] {
    mine = split_address(self.flowline);
    is_own = (to.host, to.port) == (mine.host, mine.port);
    allowed = [split_address(o) for o in self.others];
    if not is_own and (to.host, to.port) not in [(a.host, a.port) for a in allowed] {
        raise Refused("403 Forbidden");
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
        (back, out) = await self.connect(to);
        if to.line {
            out.write(to.line + b"\r\n" + one_request(rest));
        } else {
            writer.write(b"HTTP/1.1 200 Connection Established\r\n\r\n");
        }
        await asyncio.gather(pipe(reader, out), pipe(back, writer));
    } except Refused as why {
        print(f"refused {ascii(named)[:200]}: {why}", flush=True);
        writer.write(f"HTTP/1.1 {why}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".encode());
    } except asyncio.LimitOverrunError {
        writer.write(b"HTTP/1.1 431 Request Header Fields Too Large\r\nConnection: close\r\n\r\n");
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
    for address in [flowline, *others] {
        split_address(address);
    }
    asyncio.run(listen(flowline, others));
    return 0;
}
