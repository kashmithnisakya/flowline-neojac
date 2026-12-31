"""The bridge's two calls to Flowline: the sync that carries events out and messages in,
and the result."""

import asyncio;
import json;
import sys;
import time;
import from urllib.error { HTTPError }
import from urllib.request { HTTPRedirectHandler, Request, build_opener }

glob SYNC_SECONDS: float = 2.0,
     WAIT_MOST: float = 30.0,
     CALL_SECONDS: float = 20.0,
     EVENTS_A_CALL: int = 100;

class Stay(HTTPRedirectHandler) {
    override def redirect_request(
        req: Request, fp: any, code: int, msg: str, headers: any, newurl: str
    ) -> Request | None;
}

def post_text(url: str, token: str, text: str) -> tuple[int, str, float];

obj Answer {
    has status: int,
        said: dict[str, any] = {},
        hold: float = 0.0;
}

obj Line {
    has base: str,
        token: str,
        attempt: int,
        most: int = EVENTS_A_CALL,
        pause: float = SYNC_SECONDS,
        cancelled: bool = False,
        gone: str = "",
        news: asyncio.Event = asyncio.Event(),
        took: int = 0,
        ready: bool = False,
        halt: int = 0,
        ask: dict[str, any] = {},
        answer: str = "",
        prompts: list[dict[str, any]] = [],
        nudge: asyncio.Event = asyncio.Event(),
        poke: asyncio.Event = asyncio.Event(),
        git_token: str = "",
        fresh_after: float = 0.0,
        git_since: float = 0.0;

    async def call(path: str, body: dict[str, any]) -> Answer;
    def slow_down(answer: Answer);
    def heard(said: dict[str, any], relay: Relay);
    def hurry;
    async def sync(relay: Relay) -> bool;
    async def next_prompt(seconds: float) -> dict[str, any] | None;
    async def keep(relay: Relay);
    async def finish(relay: Relay, result: dict[str, any], seconds: float) -> bool;
}
