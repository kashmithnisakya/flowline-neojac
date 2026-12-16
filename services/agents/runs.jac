"""Queues a role's AI responsibilities as runs when a task lands on one of its steps."""

import json;
import logging;

glob CODING: str = "implement",
     log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def unit_key(r: any) -> str;
def pr_of(t: Task) -> list[any];
def run_repo(holder: Root, t: Task, a: Agent) -> str;
def why_not(holder: Root, t: Task, r: any) -> str;
def queue_responsibilities(
    holder: Root, t: Task, step: WorkflowStep, stamp: str, fresh_commit: bool = False
) -> str;
