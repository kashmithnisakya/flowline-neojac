"""The run API: the two routes a run's or a chat's bridge reports through, with its own
token."""

import json;
import from stdjac { Request, Response, consume_limit }

glob RUN_CALLS_PER_MINUTE: int = 120,
     RESULT_TEXT: dict[str, int] = {
         "stop": 64,
         "push": 16,
         "branch": 250,
         "base": 250,
         "head_sha": 64,
         "summary": 8000,
         "error": 1000,
     },
     ASK_KINDS: list[str] = [
         "allow_once",
         "allow_always",
         "reject_once",
         "reject_always",
     ],
     ASK_OPTIONS: int = 8,
     ASK_WORDS: int = 200;

def turned_away(status: int, why: str, headers: dict[str, str] = {}) -> Response;
def counted(raw: any) -> bool;
def keep_usage(run: AgentRun | ChatSession, usage: any);
def keep_steps(run: AgentRun, usage: any);
def note_limit(run: AgentRun);
def renew_lease(run: AgentRun | ChatSession);
def with_run(
    asked: Request,
    act: Callable[[AgentRun, dict[str, any]], Response],
    act_chat: Callable[[ChatSession, dict[str, any]], Response],
) -> Response;
def good_ask(given: any) -> bool;
def made_ask(given: dict[str, any], now: str) -> RunAsk;
def close_ask(run: AgentRun);
def keep_ask(run: AgentRun, given: any) -> bool;
def take_sync(run: AgentRun, said: dict[str, any]) -> Response;
def take_result(run: AgentRun, said: dict[str, any]) -> Response;
def ended_turns(chat: ChatSession, sent: list[dict[str, any]]);
def next_prompt(chat: ChatSession, took: int) -> dict[str, any] | None;
def take_chat_sync(chat: ChatSession, said: dict[str, any]) -> Response;
def take_chat_result(chat: ChatSession, said: dict[str, any]) -> Response;
def kept_result(said: dict[str, any]) -> RunResult;

@restspec(method=HTTPMethod.POST, path="/agent-runs/sync")
def:pub run_sync(asked: Request) -> Response;

@restspec(method=HTTPMethod.POST, path="/agent-runs/result")
def:pub run_result(asked: Request) -> Response;
