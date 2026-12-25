"""The client's side of the Agent Client Protocol, version 1, over one agent's standard streams."""

import asyncio;
import json;
import from asyncio.subprocess { PIPE, Process }

glob ACP_VERSION: int = 1,
     LINE_BYTES: int = 33554432,
     SIGN_IN_NEEDED: int = -32000,
     KEY_REFUSED: str = "401 Unauthorized",
     NOT_FOUND: int = -32601,
     LOG_LINES: int = 20;

class AgentFailed(Exception) {}

obj Agent {
    has command: list[str],
        env: dict[str, str],
        cwd: str,
        on_update: Callable[[dict[str, any]], None],
        on_ask: Callable[[dict[str, any]], any],
        child: Process | None = None,
        calls: dict[int, asyncio.Future[dict[str, any]]] = {},
        last_call: int = 0,
        session: str = "",
        ended: bool = False,
        log: list[str] = [],
        ears: list[asyncio.Task[any]] = [],
        replies: list[asyncio.Task[any]] = [];

    async def start;
    def write(message: dict[str, any]);
    async def call(method: str, params: dict[str, any]) -> dict[str, any];
    async def listen;
    async def keep_log;
    def take(line: bytes);
    def answer(asked: dict[str, any]);
    async def reply(number: any, params: dict[str, any]);
    async def open(
        servers: Callable[[bool], list[dict[str, any]]],
        ask_mode: str,
        meta: dict[str, any],
        sign_in: dict[str, any],
    );
    async def prompt(text: str) -> dict[str, any];
    def fail(why: str);
    def cancel;
    async def end;
}
