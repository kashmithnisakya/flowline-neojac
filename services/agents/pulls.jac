"""The pull request a coding run's pushed branch becomes: opened on a thread, then
linked and the task moved."""

import time;
import json;
import logging;
import threading;

glob PULL_TRIES: int = 3,
     PULL_TITLE: int = 250,
     PULL_SUMMARY: int = 6000,
     PULL_WAITS: list[int] = [20, 90];

obj Pulls {
    has news: dict[str, dict[str, any]] = {};
}

glob PULLS: threading.Shared[Pulls] = threading.Shared[Pulls](Pulls());

def log -> logging.Logger;
def files_changed(n: int) -> str;
def pull_news(name: str) -> dict[str, any];
def forget_pull(name: str);
def pull_due(news: dict[str, any]) -> bool;
def pr_arrows(holder: Root, step_id: str) -> list[list[any]];
def pull_summary(text: str) -> str;
def pull_ask(holder: Root, run: AgentRun, t: Task) -> dict[str, any];
def ask_pull(name: str, ask: dict[str, any]);
def open_on_thread(name: str, ask_text: str);
def link_pull(
    holder: Root,
    run: AgentRun,
    t: Task,
    news: dict[str, any],
    now: str,
    verb: str = "opened",
);
