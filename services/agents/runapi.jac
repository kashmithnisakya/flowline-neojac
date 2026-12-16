"""The run API: the two routes a coding run's bridge reports through, with the run's own token."""

import json;
import from stdjac { Request, Response, consume_limit }

glob RUN_CALLS_PER_MINUTE: int = 120,
     OPEN_RUN: list[str] = ["running", "waiting"],
     RESULT_TEXT: dict[str, int] = {
         "stop": 64,
         "branch": 250,
         "head_sha": 64,
         "summary": 8000,
         "error": 1000,
     };

def turned_away(status: int, why: str, headers: dict[str, str] = {}) -> Response;
def counted(raw: any) -> bool;
def keep_usage(run: AgentRun, usage: any);
def renew_lease(run: AgentRun);
def with_run(asked: Request, act: Callable[[AgentRun, dict[str, any]], Response]) -> Response;
def take_sync(run: AgentRun, said: dict[str, any]) -> Response;
def take_result(run: AgentRun, said: dict[str, any]) -> Response;

@restspec(method=HTTPMethod.POST, path="/agent-runs/sync")
def:pub run_sync(asked: Request) -> Response;

@restspec(method=HTTPMethod.POST, path="/agent-runs/result")
def:pub run_result(asked: Request) -> Response;
