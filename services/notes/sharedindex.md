# sharedindex

What Flowline keeps for no one workspace, under `root.shared`: which
workspace a GitHub App installation is bound to, the webhook deliveries
waiting for their workspace, the cached lists of a repository's issues and
pull requests, the workspaces with AI runs queued, the leases that keep
two instances off one workspace's background pass, the access tokens an
outside AI client reaches a workspace with, and the tokens a coding run's
sandbox calls back with.

On jaclang these were rows of the runtime's `jac_docs` table, written by SQL
of the app's own. neojac's store answers rows by their ids and has no query
language, so each is a node in a box under the shared root, found by walking
the box. Untyped documents (a delivery's payload, a list's items) are kept as
JSON text.

A write here is kept with the rest of the call's graph, when the call
returns: unlike the SQL it replaces it is not kept at once, and a call that
raises keeps none of it. A lease is the exception: `acquire_lease` and
`release_lease` commit, so another instance sees the lease before the work
it guards starts.

## workspace_root

A workspace's root by its id, for work that runs for no caller (a scheduled
function, a webhook): `root` is no one's there.

## keep_now

Commit, and say whether it was kept. Another instance's write getting ahead
is `False`, not an error: the caller did not get what it asked for.

## due_installations

The bound installations, the one synced longest ago first.

## QueuedWorkspace

A workspace with runs to look at. `lane` is the kind of run, so that the reviews,
the coding runs and the chats each have a queue: "", "implement" or "chat".
`served_at` is when the lane last started a sandbox there (`note_served`).

## queued_workspaces

The workspace served longest ago comes first, then the jid, so a server at its
sandbox limit takes each workspace in turn rather than the same ones every tick.

## acquire_lease

Take `key` for `ttl_seconds`, unless another owner holds it and it has not
lapsed. The same owner taking it again extends it.

## lease_holder

The owner of `key` while it has not lapsed, else "".

## AccessToken

One access token of a workspace's, for the MCP endpoint (services/mcp). It is
here and not under the workspace because the endpoint is called by no signed-in
caller: it has the shared root and must find the workspace from the token.
Only the token's SHA-256 `digest` is kept, with its last four characters for
the list. `scope` is "read" or "write".

## find_access_token

The token whose digest this is. A walk of the box, as find_installation is.

## access_tokens_of

A workspace's tokens, oldest first.

## RunToken

One of the two tokens of a coding run (services/agents/runtokens). It is here
for AccessToken's reason: the sandbox calls with no signed-in caller. `scope`
is "bridge" or "agent", and only the token's SHA-256 `digest` is kept.

## find_run_token

The run token whose digest this is, or None once it has expired. A row with no
`expires_at` reads as expired.

## stretch_run_tokens

Moves a run's tokens' end on, never back: a run waiting on a person outlives the end
they were made with.

## void_run_tokens

Forget a run's tokens, at once. It drops every expired row as well, so a run
that never settled leaves none behind: each call walks the whole box.
