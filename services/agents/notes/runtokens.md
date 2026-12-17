# runtokens

The tokens of a coding run. Its sandbox holds no account, so a token names the
run and the workspace. There are two, so the coding agent cannot post events or
a result as the bridge. They are made when a run is claimed (services/agents/coding)
and deleted when it settles.

## RUN_TOKEN_PREFIX

Tells a run token from an access token (`flw_`) before any lookup.

## RUN_TOKEN_SCOPES

"bridge" opens the run API, "agent" opens the MCP endpoint. Neither includes
the other.

## make_run_tokens

A fresh pair by scope, the one time the tokens themselves exist: put them in
the sandbox's job and nowhere else, a log line included. The run's earlier pair
is void first, so a sandbox whose run was claimed again is shut out.

## read_run_token

The row a bearer token names, if it is of the scope the route takes. It names a
run, it does not authorize one: the caller asks `open_run` next.

## open_run

The run, if it is this workspace's own and has not ended. Both routes ask this.
