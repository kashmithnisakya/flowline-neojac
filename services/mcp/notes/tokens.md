# tokens

The access tokens an outside AI client reaches a workspace with, over the MCP
endpoint (services/mcp/server). A token is shown once, when it is made; only
its SHA-256 digest is kept, in the shared index, because the endpoint runs for
no signed-in caller and must find the workspace from the token alone.

## TOKEN_PREFIX

What every token starts with, so one is told from a session's token at a
glance and by a secret scanner.

## TOUCH_MINUTES

A token's last use is stamped at most this often: a stamp on every call would
be a write on every call.

## token_digest

A token is 32 random bytes, so a plain SHA-256 is enough: there is nothing to
guess that a salt or a slow hash would protect.

## read_token

The token row a bearer token names, or None. The caller still has to find
the row's workspace (workspace_root): a token outlives nothing, but a store
reset can leave a row whose root is gone.

## ListAccessTokens.reports

The caller's workspace's tokens, oldest first. Never a token.

## CreateAccessToken.name

Make a token. Reports {"ok", "token", "row"}: the one time the token itself
leaves the server. `scope` is "read" or "write"; write includes read.

## RevokeAccessToken.token_id

Forget a token, at once: the next call with it is refused. Only a token of
the caller's own workspace is found, so a foreign id reports {"ok": False}.
