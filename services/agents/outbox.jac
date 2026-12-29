"""What a run's move writes to GitHub on a project that runs on its own: planned on the
tick, sent on a thread."""

import time;
import json;
import logging;
import threading;

glob POST_TRIES: int = 3,
     POST_WAITS: list[int] = [20, 90],
     CHECKS_WAIT: int = knob(
         "FLOWLINE_CHECKS_SECONDS", RUN_LIMITS["checks_minutes"] * 60, 1
     ),
     CHECKS_POLL: int = knob("FLOWLINE_CHECKS_POLL_SECONDS", 60, 1),
     DONE: float = -1.0,
     DUE: str = "due";

obj Posts {
    has news: dict[str, dict[str, any]] = {};
}

glob POSTS: threading.Shared[Posts] = threading.Shared[Posts](Posts());

def log -> logging.Logger;
def plan_post(holder: Root, run: AgentRun, t: Task, wanted: RunPost);
def post_with(p: RunPost, change: dict[str, any]) -> RunPost;
def due_posts(holder: Root) -> list[AgentRun];
def verdict_comment(holder: Root, run: AgentRun, after: str) -> str;
def post_ask(holder: Root, run: AgentRun, t: Task) -> dict[str, any];
def post_due(news: dict[str, any]) -> bool;
def brief(result: dict[str, any]) -> dict[str, any];
def again(got: dict[str, any]) -> bool;
def part_state(got: dict[str, any], last: bool) -> str;
def failed_words(got: dict[str, any]) -> str;
def waited_words(seconds: int) -> str;
def end_post(holder: Root, run: AgentRun, t: Task, said: list[str], now: str);
def keep_merge(
    holder: Root,
    run: AgentRun,
    t: Task,
    ask: dict[str, any],
    got: dict[str, any],
    last: bool,
    now: str,
) -> dict[str, any];
def keep_post(
    holder: Root, run: AgentRun, t: Task, news: dict[str, any], now: str
) -> float;
def tend_posts(holder: Root, runs: list[AgentRun], now: str) -> dict[str, any];
def start_posts(sent: dict[str, any]);
def send_post(name: str, ask_text: str);
