"""The two tokens a run's or a chat's sandbox calls Flowline with: handed out once, kept only as digests."""

import secrets;

glob RUN_TOKEN_PREFIX: str = "flr_",
     RUN_TOKEN_SCOPES: list[str] = ["bridge", "agent"],
     CHAT_TOKEN_SCOPES: list[str] = ["bridge", "chat"],
     OPEN_RUN: list[str] = ["running", "waiting"];

def make_run_tokens(
    run_jid: str, root_jid: str, expires_at: str, scopes: list[str] = RUN_TOKEN_SCOPES
) -> dict[str, str];
def read_run_token(token: str, scope: str) -> RunToken | None;
def open_run(holder: Root, run_jid: str) -> AgentRun | None;
def open_chat(holder: Root, chat_jid: str) -> ChatSession | None;
