"""Queues the coding agents that wake on a step as runs when a task lands there."""

import json;
import logging;

glob CODING: str = "implement",
     CHAT: str = "chat",
     OPEN_PULL: list[str] = ["", "open", "draft"],
     log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def run_repo(holder: Root, t: Task, a: Agent) -> str;
def open_pull_of(t: Task, full_name: str) -> int;
def edits_on(holder: Root, step_id: str, a: Agent) -> bool;
def contents_short(holder: Root) -> bool;
def why_not(holder: Root, t: Task, a: Agent, step_id: str) -> str;
def queue_agents(holder: Root, t: Task, step: WorkflowStep, stamp: str) -> str;
