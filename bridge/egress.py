"""The sandbox's one way out: an HTTP proxy that reaches only the addresses named when it starts.

    egress.py <Flowline's host:port> <host:port> ...

Flowline's own address may be private, since a developer runs it on this machine. Every other name
must resolve to a public address, so no name can be pointed at the server's own network.
"""

import asyncio
import ipaddress
import sys
from urllib.parse import urlsplit

PORT = 3128
HEAD_SECONDS = 10
CONNECT_SECONDS = 15


class Refused(Exception):
    """The answer a call gets instead of a connection: a status line's text."""


def split_address(text: str) -> tuple[str, int]:
    """`host:port` as a lowercase name and a number. Raises ValueError for anything else."""
    parts = urlsplit("//" + text)
    if not parts.hostname or parts.port is None or parts.username or parts.path:
        raise ValueError(text)
    return parts.hostname.rstrip("."), parts.port


def wanted(line: bytes) -> tuple[str, int, bytes]:
    """The host and port a request line asks for, and the line to send on (empty for CONNECT)."""
    try:
        method, target, version = line.decode("ascii").split(" ")
        if method == "CONNECT":
            return (*split_address(target), b"")
        url = urlsplit(target)
        if url.scheme != "http" or not url.hostname or url.username:
            raise ValueError(target)
        path = (url.path or "/") + ("?" + url.query if url.query else "")
        return (
            url.hostname.rstrip("."),
            url.port or 80,
            f"{method} {path} {version}".encode("ascii"),
        )
    except ValueError:
        raise Refused("400 Bad Request") from None


def is_public(address: str) -> bool:
    ip = ipaddress.ip_address(address.split("%")[0])
    return (getattr(ip, "ipv4_mapped", None) or ip).is_global


class Egress:
    def __init__(self, own: str, others: list[str]):
        self.own = split_address(own)
        self.allowed = {self.own, *(split_address(o) for o in others)}

    async def look_up(self, host: str, port: int) -> list[str]:
        found = await asyncio.get_running_loop().getaddrinfo(host, port, type=1)
        return [entry[4][0] for entry in found]

    async def connect(self, host: str, port: int):
        """Connects to the address that was checked, never to the name again."""
        if (host, port) not in self.allowed:
            raise Refused("403 Forbidden")
        try:
            addresses = await self.look_up(host, port)
        except OSError:
            raise Refused("502 Bad Gateway") from None
        if (host, port) != self.own:
            addresses = [a for a in addresses if is_public(a)]
            if not addresses:
                raise Refused("403 Forbidden")
        for address in addresses:
            try:
                return await asyncio.wait_for(
                    asyncio.open_connection(address, port), CONNECT_SECONDS
                )
            except (OSError, asyncio.TimeoutError):
                continue
        raise Refused("502 Bad Gateway")

    async def serve(self, reader, writer):
        asked = "?"
        out_writer = None
        try:
            try:
                head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), HEAD_SECONDS)
            except asyncio.LimitOverrunError:
                raise Refused("431 Request Header Fields Too Large") from None
            first, _, rest = head.partition(b"\r\n")
            host, port, line = wanted(first)
            asked = f"{host}:{port}"
            out_reader, out_writer = await self.connect(host, port)
            if line:
                out_writer.write(line + b"\r\n" + one_request(rest))
            else:
                writer.write(b"HTTP/1.1 200 Connection Established\r\n\r\n")
            await asyncio.gather(pipe(reader, out_writer), pipe(out_reader, writer))
        except Refused as why:
            print(f"refused {ascii(asked)[:200]}: {why}", flush=True)
            writer.write(f"HTTP/1.1 {why}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".encode())
        except (OSError, asyncio.IncompleteReadError, asyncio.TimeoutError):
            pass
        finally:
            writer.close()
            if out_writer:
                out_writer.close()


def one_request(headers: bytes) -> bytes:
    """The headers of a plain request, made to close after it, so the next one is checked afresh."""
    dropped = (b"connection:", b"proxy-connection:", b"proxy-authorization:", b"keep-alive:")
    kept = [h for h in headers.split(b"\r\n") if h and not h.lower().startswith(dropped)]
    return b"\r\n".join([*kept, b"Connection: close", b"", b""])


async def pipe(reader, writer):
    try:
        while data := await reader.read(65536):
            writer.write(data)
            await writer.drain()
        if writer.can_write_eof():
            writer.write_eof()
    except OSError:
        writer.close()


async def main(own: str, others: list[str]):
    server = await asyncio.start_server(Egress(own, others).serve, "0.0.0.0", PORT)
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1], sys.argv[2:]))
