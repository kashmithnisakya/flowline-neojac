"""One run or one chat's sandbox, from its job to its result: clone, start the agent,
prompt it, report."""

import asyncio;
import json;
import os;
import pwd;
import sys;
import time;

glob OPEN_SECONDS: float = 180.0,
     CANCEL_SECONDS: float = 10.0,
     TURN_CHECK_SECONDS: float = 0.5,
     REPORT_SECONDS: float = 600.0,
     SECRET_CHARS: int = 8,
     ASK_CHECK_SECONDS: float = 0.5,
     ASK_SLACK_SECONDS: float = 30.0,
     DIFF_CHARS: int = 20000,
     PUSH_OPTIONS: list[dict[str, str]] = [
         {"id": "push", "name": "Push and open a pull request", "kind": "allow_once"},
         {"id": "keep", "name": "Do not push", "kind": "reject_once"},
     ],
     ONTO_OPTIONS: list[dict[str, str]] = [
         {"id": "push", "name": "Push onto the pull request", "kind": "allow_once"},
         {"id": "keep", "name": "Do not push", "kind": "reject_once"},
     ],
     HOLDS_SECRET: str = "The change holds a secret of this run's, so nothing was "
         "pushed.",
     LIMIT_STOPS: list[str] = ["time_limit", "step_limit", "cost_limit"];

obj Run {
    has job: dict[str, any],
        work: str,
        kept: str,
        agent_user: str,
        relay: Relay,
        line: Line,
        agent: Agent | None = None,
        door: Door | None = None,
        checkout: Checkout | None = None,
        stopping: bool = False,
        one_ask: asyncio.Lock = asyncio.Lock(),
        began: float = 0.0,
        paused: float = 0.0,
        asking_since: float = 0.0,
        files: int = -1,
        shipped: dict[str, any] = {},
        limit: str = "";

    def mcp_token -> str;
    def servers(over_http: bool) -> list[dict[str, any]];
    def heard(update: dict[str, any]);
    def check_limits;
    def cost_over -> bool;
    async def asked(params: dict[str, any]) -> dict[str, any];
    async def ask_person(
        params: dict[str, any], step: dict[str, any]
    ) -> dict[str, any];
    async def wait_for(asked: dict[str, any]) -> str;
    def ended -> bool;
    def worked -> float;
    async def keep_time(
        doing: asyncio.Task[str], told: asyncio.Task[any], seconds: float
    );
    def rules -> dict[str, any];
    def may_edit -> bool;
    def made_agent -> Agent;
    def count_tokens(done: dict[str, any]);
    async def open_agent;
    async def drive -> str;
    async def turn(n: int, text: str, seconds: float) -> str;
    async def chat -> str;
    async def stop(doing: asyncio.Task[str]) -> str;
    def pr_line -> str;
    async def hold(diff: str, sizes: dict[str, int] = {}) -> str;
    async def ship -> str;
    async def hand_over(stop: str, error: str) -> int;
    async def go -> int;
}

def say(text: str);
def changed_files(n: int) -> str;
def limit_words(stop: str, limits: dict[str, any]) -> str;
def secrets_of(job: dict[str, any]) -> list[str];
def made_run(job: dict[str, any], work: str, kept: str, agent_user: str) -> Run;
def carry_out(job_file: str, work: str, agent_user: str) -> int;
