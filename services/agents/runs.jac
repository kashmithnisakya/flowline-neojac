"""Queues the coding agents that wake on a step as runs when a task lands there."""

import json;
import logging;

glob CODING: str = "implement",
     CHAT: str = "chat",
     OPEN_PULL: list[str] = ["", "open", "draft"],
     BRANCH_PREFIX: str = "flowline/",
     log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def run_repo(holder: Root, t: Task, a: Agent) -> str;
def open_pull_of(t: Task, full_name: str) -> int;
def pull_branch(holder: Root, t: Task, number: int, full_name: str) -> str;
def follow_up_of(
    holder: Root, t: Task, number: int, full_name: str, step_id: str, a: Agent
) -> int;
def rounds_used(number: int, used: int) -> str;
def pushed_head(holder: Root, t: Task, number: int, full_name: str) -> str;
def rounds_over(holder: Root, t: Task, onto: WorkflowStep) -> str;
def after_merge(holder: Root, step_id: str) -> bool;
def edit_spent(holder: Root, t: Task, step_id: str, run_id: str) -> bool;
def edits_on(holder: Root, t: Task, step_id: str, a: Agent, run_id: str = "") -> bool;
def contents_short(holder: Root) -> bool;
def why_not(holder: Root, t: Task, a: Agent, step_id: str) -> str;
def queue_agents(holder: Root, t: Task, step: WorkflowStep, stamp: str) -> str;
