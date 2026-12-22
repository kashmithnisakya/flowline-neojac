"""One run or one chat's sandbox, from its job to its result: clone, start the agent, prompt it, report."""

import asyncio;
import json;
import os;
import pwd;
import sys;

glob OPEN_SECONDS: float = 180.0,
     CANCEL_SECONDS: float = 10.0,
     TURN_CHECK_SECONDS: float = 0.5,
     REPORT_SECONDS: float = 600.0,
     SECRET_CHARS: int = 8;

obj Run {
    has job: dict[str, any],
        work: str,
        kept: str,
        agent_user: str,
        relay: Relay,
        line: Line,
        agent: Agent | None = None,
        checkout: Checkout | None = None,
        stopping: bool = False;

    def mcp_token -> str;
    def servers(over_http: bool) -> list[dict[str, any]];
    def heard(update: dict[str, any]);
    def asked(params: dict[str, any]) -> dict[str, any];
    def rules -> dict[str, any];
    def may_edit -> bool;
    def made_agent -> Agent;
    def count_tokens(done: dict[str, any]);
    async def open_agent;
    async def drive -> str;
    async def turn(n: int, text: str, seconds: float) -> str;
    async def chat -> str;
    async def stop(doing: asyncio.Task[str]) -> str;
    async def hand_over(stop: str, error: str) -> int;
    async def go -> int;
}

def say(text: str);
def secrets_of(job: dict[str, any]) -> list[str];
def made_run(job: dict[str, any], work: str, kept: str, agent_user: str) -> Run;
def carry_out(job_file: str, work: str, agent_user: str) -> int;
