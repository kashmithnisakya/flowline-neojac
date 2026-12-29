"""The MCP endpoint, POST /mcp: how an AI client outside Flowline reads a workspace and
works its tasks."""

import os;
import json;
import base64;
import logging;
import from urllib.parse { urlparse }
import from stdjac { Request, Response, consume_limit }

glob log: logging.Logger = logging.getLogger("flowline.mcp"),
     MCP_VERSION: str = "2026-07-28",
     LEGACY_VERSIONS: list[str] = ["2025-11-25", "2025-06-18", "2025-03-26"],
     SERVER_NAME: str = "flowline",
     SERVER_TITLE: str = "Flowline",
     SERVER_VERSION: str = "0.1.3",
     MAX_BODY_BYTES: int = 1048576,
     CALLS_PER_MINUTE: int = 120,
     LIST_TTL_MS: int = 300000,
     CHAT_WRITES: list[str] = ["create_task", "update_task", "move_task"],
     CHAT_FIELDS: list[str] = ["task_id", "due_date", "pr_link"],
     INSTRUCTIONS: str = "Flowline is a team's flow line and task tracker. Call "
         "get_workspace first: it gives the projects and flow line steps, and the ids "
         "the other tools take. A task sits on one step of its project's flow line; "
         "move_task moves it and a step's entry rules can refuse the move.";

obj Caller {
    has holder: Root,
        id: str,
        may_write: bool,
        run_task: str = "",
        run_id: str = "",
        access: AccessToken | None = None,
        chat: ChatSession | None = None;
}

def caller_of(token: str) -> Caller | None;
def reply(status: int, said: dict[str, any], headers: dict[str, str] = {}) -> Response;
def rpc_error(
    status: int, id: any, code: int, message: str, data: dict[str, any] = {}
) -> Response;
def rpc_result(id: any, result: dict[str, any], modern: bool) -> Response;
def allowed_origins -> list[str];
def origin_allowed(origin: str, host: str) -> bool;
def bearer_of(header: str) -> str;
def header_name(raw: str) -> str;
def headers_problem(asked: Request, method: str, params: dict[str, any]) -> str;
def meta_problem(params: dict[str, any]) -> str;
def server_info -> dict[str, str];
def instructions(run_task: str) -> str;
def discovered(run_task: str) -> dict[str, any];
def initialized(params: dict[str, any], run_task: str) -> dict[str, any];
def tool_result(outcome: dict[str, any]) -> dict[str, any];
def tools_for(who: Caller) -> list[dict[str, any]];
def chat_refusal(chat: ChatSession, name: str, args: dict[str, any]) -> str;
def answer_call(who: Caller, id: any, params: dict[str, any], modern: bool) -> Response;
def not_allowed -> Response;
def dispatch(
    who: Caller, id: any, method: str, params: dict[str, any], modern: bool
) -> Response;

@restspec(method=HTTPMethod.POST, path="/mcp")
def:pub mcp_post(asked: Request) -> Response;

@restspec(method=HTTPMethod.GET, path="/mcp")
def:pub mcp_get(asked: Request) -> Response;

@restspec(method=HTTPMethod.DELETE, path="/mcp")
def:pub mcp_delete(asked: Request) -> Response;
