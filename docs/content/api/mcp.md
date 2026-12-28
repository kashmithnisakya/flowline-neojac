# MCP server

Flowline serves the [Model Context Protocol](https://modelcontextprotocol.io)
at one route of its own, so an AI client such as Claude or Cursor can read a
workspace and work its tasks. A client is let in by an access token the
workspace makes, never by a person's session. Sources: `services/mcp/`.
{ .fl-lede }

To connect a client, follow [Connect an AI client](../get-started/mcp.md). This
page is the reference.

## The endpoint

`POST /mcp`, a function at a path of its own (`mcp_post`), not a walker. One
request is one JSON-RPC message and one JSON answer: the server keeps no
session, opens no stream and never calls the client back.

```mermaid
sequenceDiagram
    participant C as AI client
    participant M as POST /mcp
    participant I as Shared index
    participant W as Workspace graph
    C->>M: tools/call + Authorization: Bearer flw_...
    M->>I: the token's SHA-256 digest
    I-->>M: the workspace it belongs to, and its scope
    M->>W: spawn the tool's walker on that workspace's root
    W-->>M: the walker's report
    M-->>C: the tool's result, as text and as structured content
```

### Who is calling

The caller sends an access token as a bearer token. A token is made on the
Settings window's MCP section (or by `CreateAccessToken` below), belongs to
one workspace, and is `read` or `write`. A signed-in session's token is not
an access token and is refused here; an access token is refused everywhere
else.

### A coding run's token

The coding agent of a [coding run](../concepts/coding-runs.md) calls this
endpoint too, with a token made for that run (`flr_...`). It is nobody's to
make or copy: the server puts it in the run's sandbox when the run starts.

| | An access token | A run's token |
| --- | --- | --- |
| Reads | The whole workspace | Its task's project: `get_workspace` lists that project alone, a list, the board and the flow line are that project's, and another project's task, list, board or flow line is refused |
| Writes | Any task, with a `write` token | The run's own task: `update_task`, `add_checklist_item`, `set_checklist_item`, `finish_step` |
| `create_task`, `move_task` | With a `write` token | Not listed, and refused |
| `finish_step` | Not listed, and refused | Listed |
| Works until | It is revoked | The run ends or is cancelled |
| Is told | What Flowline is | Its task's id as well, in `instructions`, so `server/discover` says `cacheScope: "private"` |

A run has a second token, for the [run API](run-api.md#a-runs-two-tokens). That
one is refused here.

### A chat's token

The agent behind the [chat](chat.md) calls this endpoint with a token of its
own (`flr_...`), which the server puts in the chat's sandbox when its session
starts. It is listed the reading tools, `create_task`, `move_task`, and
`update_task` with `due_date` and `pr_link` alone, the two things a step's entry
rules can ask for. Every other write is refused. These work only while the chat answers a
message: between messages, and once **Stop** is pressed, they are refused too.
A move obeys the step's entry rules, and either has the effects it has on the
board, a coding run or a GitHub issue included. The token works until the chat's session ends: after 10 quiet
minutes, or 2 hours at most. The chat's bridge token is refused here too.

### Checks, in order

| Response | Cause |
| --- | --- |
| `413` | Body larger than 1 MiB |
| `403` | An `Origin` header that is neither the app's own nor listed in `FLOWLINE_MCP_ORIGINS`. A request with no `Origin`, which is most clients, passes |
| `401` with `WWW-Authenticate: Bearer` | No token, an unknown or revoked one, one whose workspace is gone, or one of a run that has ended or was cancelled |
| `429` with `Retry-After` | More than 120 calls in a minute with one token |
| `400`, error `-32022` | An `MCP-Protocol-Version` the server does not serve; `data.supported` lists the ones it does |
| `400`, error `-32700` or `-32600` | A body that is not JSON, is a batch, or is not a JSON-RPC 2.0 message |
| `400`, error `-32020` | 2026-07-28 only: `Mcp-Method` or `Mcp-Name` missing or not what the body says |
| `400`, error `-32602` | 2026-07-28 only: no `_meta` protocol version or client capabilities; an unknown tool; arguments that are no object |
| `404`, error `-32601` | 2026-07-28 only: a method the server does not have |
| `405` with `Allow: POST` | `GET` or `DELETE`: there is no stream to open and no session to end |

A notification (a message with no `id`) is answered `202` with no body.

## Protocol revisions

The `MCP-Protocol-Version` header picks the shape of the conversation.

| Header | Shape | Methods |
| --- | --- | --- |
| `2026-07-28` | Stateless: every request stands alone, carries `Mcp-Method` (and `Mcp-Name` for a tool call) and its `_meta`; every result carries `resultType` | `server/discover`, `tools/list`, `tools/call`, `ping` |
| `2025-11-25`, `2025-06-18`, `2025-03-26`, or none | The older handshake: `initialize`, then calls. No session id is issued, so the calls stand alone here too. An unknown method is a JSON-RPC error in a `200` | `initialize`, `tools/list`, `tools/call`, `ping` |

`tools/list` is answered for the token: a `read` token is listed the five
reading tools only, a run's token those and the four it may write with, a
chat's token those and the three it may write with, and
the 2026-07-28 result says `cacheScope: "private"` for that reason.

=== "2026-07-28"

    ```bash
    curl -X POST http://127.0.0.1:8000/mcp \
      -H "Authorization: Bearer $FLOWLINE_TOKEN" \
      -H "Content-Type: application/json" \
      -H "MCP-Protocol-Version: 2026-07-28" \
      -H "Mcp-Method: tools/call" \
      -H "Mcp-Name: list_tasks" \
      -d '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {
            "name": "list_tasks", "arguments": {"scope": "attention"},
            "_meta": {"io.modelcontextprotocol/protocolVersion": "2026-07-28",
                      "io.modelcontextprotocol/clientCapabilities": {}}}}'
    ```

=== "Older revisions"

    ```bash
    curl -X POST http://127.0.0.1:8000/mcp \
      -H "Authorization: Bearer $FLOWLINE_TOKEN" \
      -H "Content-Type: application/json" \
      -d '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {
            "name": "list_tasks", "arguments": {"scope": "attention"}}}'
    ```

## Tools

Each tool runs an existing walker on the token's workspace, so a tool does
what the same action does in the app: a step's entry rules apply, the move is
logged, the tallies move, and a GitHub write-back the workspace switched on
follows a move.

| Tool | Scope | Walker | Answers |
| --- | --- | --- | --- |
| `get_workspace` | read | [`GetWorkspace`](board.md) | Projects, the flow line's steps, the default project: the ids the other tools take |
| `get_flow_line` | read | [`GetFlowLine`](flow-lines.md) | Each step in order: kind, owning role, entry rules, task count, the steps it leads to |
| `get_board` | read | [`BoardSnapshot`](board.md) | One project's working set grouped by step |
| `list_tasks` | read | [`ListTasks`](tasks.md) | A page of tasks by scope, title search, project, step, priority, category or tag |
| `get_task` | read | [`GetTask`](tasks.md) | One task with its notes and checklist items |
| `create_task` | write | [`CreateTask`](tasks.md) | The new task. No project means the default one, no step the first. A `note` says why its GitHub issue was not opened, where the project opens one for each new task |
| `update_task` | write | [`UpdateTask`](tasks.md) | The task after the change. Only the fields given change |
| `move_task` | write | [`MoveTask`](tasks.md) | The task on its new step, or why the step refused it |
| `add_checklist_item` | write | [`AddChecklistItem`](tasks.md) | The task with the new item |
| `set_checklist_item` | write | [`SetChecklistItem`](tasks.md) | The task with the item ticked, unticked or reworded |
| `finish_step` | a run only | none: the run itself | The verdict kept, the step's verdicts, and whether it moves the task. One of the verdicts the run's step offers (an arrow's `verdict`, `summary` on a done step, or `hold`) and a comment. On a project that runs on its own the task moves along that arrow once the run ends, and the comment goes on the task's issue. A model key the workspace saved is kept as `[hidden]`. A second call replaces the first |

There is no tool that deletes, and none that changes projects, the flow line
or settings.

### A tool's answer

A tool that worked answers its data twice, as the protocol asks: as JSON text
in `content` and as the same object in `structuredContent`.

```json
{
  "content": [{ "type": "text", "text": "{\"task\": {\"id\": \"...\", \"title\": \"Fix sign-in\", \"step\": \"Building\"}}" }],
  "structuredContent": { "task": { "id": "...", "title": "Fix sign-in", "step": "Building" } },
  "isError": false
}
```

A tool that did not is still a result, with `isError: true` and one sentence
the model can act on:

| Message | Cause |
| --- | --- |
| `The task stayed where it was: Ready needs a due date.` | A step's entry rule refused the move (`Not created: ...` for a new task) |
| `No task with that id in this workspace.` | An unknown id, or one of another workspace: the two are told apart by nothing |
| `This access token is read only. ...` | A writing tool called with a `read` token |
| `A run may not use move_task.`, `This run may change only its own task, <id>.` | What a run's token may not do |
| `Missing argument: title.`, `due_date must be a date like 2026-12-31, or empty.` | Arguments that do not fit the tool's schema. Unknown arguments are refused, not ignored |

`update_task` reads the task and sends every field back with the given ones
changed, because [`UpdateTask`](tasks.md) overwrites every field it is sent.

## Access tokens

The three walkers behind the Settings window's MCP section. They take a
signed-in session like every other walker; an access token cannot call them,
so a client can never make itself another token.

A token is `flw_` and 43 random characters. It is reported once, by
`CreateAccessToken`. The server keeps its SHA-256 digest and last four
characters in the shared index, beside the id of the workspace it belongs to.

::: walker ListAccessTokens

**Reports** the workspace's tokens, oldest first, as [`AccessTokenView`](types.md#accesstokenview)
rows. Never a token.

::: walker CreateAccessToken

**Reports**

```json
{ "ok": true, "token": "flw_...", "row": { "id": "...", "name": "Claude on my laptop", "scope": "read", "last_four": "x9Qd", "created_at": "2026-12-10T08:00:00Z", "last_used_at": "" } }
```

or `{ "ok": false, "error": "...", "message": "..." }`:

| `error` | Cause |
| --- | --- |
| `bad_name` | No name, or one over 60 characters |
| `bad_scope` | A scope that is neither `read` nor `write` |
| `too_many` | The workspace already has 20 tokens |

::: walker RevokeAccessToken

**Reports** `{ "ok": true }`, or `{ "ok": false }` for an id that is not one of
this workspace's tokens. The next call with a revoked token is `401`.

### Testing locally

CI drives the endpoint with `tests/smoke/mcp_gate.py`: both protocol shapes,
every tool against the walker it wraps, a read-only token, a revoked token,
the per-token limit, and two workspaces whose tokens reach nothing of each
other.
