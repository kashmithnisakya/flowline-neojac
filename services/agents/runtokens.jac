"""The two tokens a coding run's sandbox calls Flowline with: handed out once, kept only as digests."""

import secrets;

glob RUN_TOKEN_PREFIX: str = "flr_",
     RUN_TOKEN_SCOPES: list[str] = ["bridge", "agent"];

def make_run_tokens(run_jid: str, root_jid: str, expires_at: str) -> dict[str, str];
def read_run_token(token: str, scope: str) -> RunToken | None;
