"""Queues the coding agents that wake on a step as runs when a task lands there."""

import json;
import logging;

glob CODING: str = "implement",
     log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def run_repo(holder: Root, t: Task, a: Agent) -> str;
def why_not(holder: Root, t: Task, a: Agent) -> str;
def queue_agents(holder: Root, t: Task, step: WorkflowStep, stamp: str) -> str;
