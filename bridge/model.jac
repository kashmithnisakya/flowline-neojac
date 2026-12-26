"""The agent's way to its model: a door on 127.0.0.1 that puts on each request the key only the bridge holds."""

import asyncio;
import base64;
import hmac;
import os;
import ssl;
import sys;
import from urllib.parse { urlsplit }

glob DOOR_HEAD_SECONDS: float = 30.0,
     DOOR_CONNECT_SECONDS: float = 15.0,
     DOOR_HOST: str = "127.0.0.1",
     STAND_IN: str = "sk-ant-flowline-",
     NOT_SENT: tuple[bytes, ...] = (
         b"connection:",
         b"proxy-connection:",
         b"proxy-authorization:",
         b"keep-alive:",
         b"host:",
         b"x-api-key:",
         b"authorization:",
     );

obj Door {
    has to: str,
        key: str,
        header: str,
        stand_in: str,
        proxy: str = "",
        proxy_key: str = "",
        url: str = "",
        server: asyncio.Server | None = None;

    async def open -> str;
    async def reach -> tuple[asyncio.StreamReader, asyncio.StreamWriter];
    async def serve(reader: asyncio.StreamReader, writer: asyncio.StreamWriter);
    def close;
}

def made_stand_in -> str;
def presented(rows: list[bytes]) -> str;
def passed_on(rows: list[bytes]) -> list[bytes];
def answer(status: str) -> bytes;
def made_door(lend: dict[str, any], proxy_key: str) -> Door;
