"""The sandbox's one way out: an HTTP proxy that reaches only the addresses it is started with."""

import asyncio;
import ipaddress;
import from urllib.parse { urlsplit }

glob EGRESS_PORT: int = 3128,
     HEAD_SECONDS: float = 10.0,
     CONNECT_SECONDS: float = 15.0,
     DROPPED: tuple[bytes, ...] = (
         b"connection:",
         b"proxy-connection:",
         b"proxy-authorization:",
         b"keep-alive:",
     );

class Refused(Exception) {}

obj Asked {
    has host: str,
        port: int,
        line: bytes = b"";
}

def split_address(text: str) -> Asked;
def wanted(line: bytes) -> Asked;
def is_public(address: str) -> bool;
def one_request(headers: bytes) -> bytes;
async def pipe(reader: asyncio.StreamReader, writer: asyncio.StreamWriter);

obj Egress {
    has flowline: str,
        others: list[str];

    async def look_up(host: str, port: int) -> list[str];
    async def connect(to: Asked) -> tuple[asyncio.StreamReader, asyncio.StreamWriter];
    async def serve(reader: asyncio.StreamReader, writer: asyncio.StreamWriter);
}

async def listen(flowline: str, others: list[str]);
def keep_door(flowline: str, others: list[str]) -> int;
