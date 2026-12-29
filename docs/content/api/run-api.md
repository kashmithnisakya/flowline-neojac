# Run API

How a [coding run](../concepts/coding-runs.md)'s sandbox, or a
[chat](chat.md)'s, reports back. The bridge, Flowline's own program in the
sandbox, calls these two routes with a token made for that one run or chat;
Flowline never calls in. Source:
`services/agents/runapi.jac`.
{ .fl-lede }

You do not call these yourself. A person reads a run with
[`ListRunEvents`](agents.md#listrunevents) and ends one with
[`CancelRun`](agents.md#cancelrun). A server with no
[sandbox host](../get-started/sandbox-host.md) starts no run, so nobody holds
such a token there.

```mermaid
sequenceDiagram
    participant B as Bridge
    participant R as Run API
    participant G as The run, in the workspace's graph
    loop every 2 seconds
        B->>R: POST /agent-runs/sync (events, usage)
        R->>G: store the events it does not hold
        R-->>B: stored, cancel
    end
    B->>R: POST /agent-runs/result (stop, summary, usage)
    R->>G: hold the result
    Note over G: a scheduled pass settles the run within seconds
```

## The two routes

Both are functions at a path of their own, not walkers. Each takes a JSON
object and the bridge's token as a bearer token.

| Route | Sends | Answers |
| --- | --- | --- |
| `POST /agent-runs/sync` | `attempt`, and any of `events`, `usage`, `ask` and `fresh_token`; a chat's also `took` and `ready` | `{"ok": true, "stored", "cancel", "answer", "repo_token"}`, and a chat's `prompt` and `halt` |
| `POST /agent-runs/result` | `attempt`, `stop`, and any of `changed`, `files`, `push`, `branch`, `head_sha`, `base`, `summary`, `error` and `usage` | `{"ok": true}` |

```http
POST /agent-runs/sync
Authorization: Bearer flr_...
Content-Type: application/json

{"attempt": 1, "events": [
  {"seq": 1, "kind": "notice", "title": "Cloned acme/docs at main, commit 1f3c9aa"},
  {"seq": 2, "kind": "step", "ref": "call-1", "tool": "read", "status": "in_progress", "title": "Read README.md", "path": "README.md"}
], "usage": {}}
```

```json
{ "ok": true, "stored": 2, "cancel": false, "answer": null, "repo_token": null }
```

- **`stored`** is the highest event number the run holds. An event at or under
  it is skipped, so a sync that got no answer is sent again as it was.
- **`cancel`** is true once someone cancelled the run, or its task was deleted.
  The bridge then stops the agent and sends its result.
- **`answer`** is `{"ref", "option"}` once a person has answered the run's open
  ask, and null before that. A chat's is always null: a chat never asks.
- **`fresh_token`**, sent as `true`, asks for a new repository token once the
  one the run cloned with is older than the job's `repo.fresh_seconds` (2,700,
  45 minutes). The bridge sends it with each sync until one comes. The server
  mints it apart from the request, at most once a minute for a run, and a
  later sync's **`repo_token`** carries it once: `{"token", "expires_at"}`, null
  otherwise. The bridge keeps it for git and hides it like every other secret
  of the job. See [the clone](../concepts/coding-runs.md#the-clone).
- **A sync keeps the run alive.** A run that says nothing for 90 seconds is
  taken for lost. A sync with nothing new writes nothing, unless less than half
  of that is left.
- **The first result of an attempt stands.** A second one is answered
  `{"ok": true}` and changes nothing.

### An ask

When the agent asks to do something only a person may allow (an edit in suggest
mode, a command off the agent's list), the bridge sends the ask with every sync
until it is settled, one at a time:

```json
{ "ask": { "ref": "toolu_01", "tool": "edit", "title": "Edit calc.py",
           "body": "--- calc.py\n+++ calc.py\n-old line\n+new line",
           "options": [{ "id": "allow", "name": "Yes", "kind": "allow_once" },
                       { "id": "reject", "name": "No", "kind": "reject_once" }] } }
```

- **The first sync that carries a new `ref`** turns the run `waiting` until
  `ask_until`, 30 minutes on. The same ask again writes nothing.
- **`body`** is the change as old lines then new ones, or the command; at most
  20,000 characters, and every secret of the job hidden.
- **The first sync without it** turns the run `running` again. A wait does not
  count against the run's time, and each ask moves the run's tokens' end on.
- **Nobody answering by `ask_until`** fails the run: "Nobody answered the agent in
  time."
- **`options`** holds 1 to 8, each with an `id` and a `kind` the protocol knows. The
  bridge offers a person the agent's once options only.

### A chat's sync

A chat's bridge keeps one session open and takes its messages through the
sync. It also syncs at once after the session opens and after each answer, so
the next message does not wait 2 seconds.

| Field | Way | Meaning |
| --- | --- | --- |
| `took` | Sent | The number of the last message the bridge has taken |
| `ready` | Sent | The session is open, so the page stops saying "Starting the agent" |
| `prompt` | Answered | `{"n", "text"}`: the next message, or null |
| `halt` | Answered | The number of the message whose answer to stop; the bridge sends the agent `session/cancel` |

A `turn` event ends each answer: `ref` is the message's number and `status` the
agent's stop reason. The server never writes a chat's events itself; it marks
the message answered when that event comes. A chat's result says why its
session ended: `idle` after 10 quiet minutes, `cancelled`, `time_limit` (2 hours)
or `failed`.

## Checks, in order

| Status | `error` | Cause |
| --- | --- | --- |
| `413` | `too_large` | The body is over 1 MiB |
| `401` with `WWW-Authenticate: Bearer` | `bad_token` | No token, or one that is unknown, expired, void, or not the bridge's |
| `429` with `Retry-After` | `too_many` | Over 120 calls in a minute with one token |
| `400` | `bad_body` | Not a JSON object |
| `409` | `stale` | `attempt` is not the run's current one, or the run is not open |
| `400` | `bad_events` | `events` is no list, or one of them has no `kind` or no whole `seq` from 1 up. Nothing is stored. |
| `400` | `bad_ask` | An `ask` with no `ref`, no options, more than 8, an option with no `id` or a `kind` the protocol does not know, or two options with one `id`. Nothing is stored. |
| `400` | `bad_result` | A result without a `stop`. Nothing is stored. |

A refusal is `{"ok": false, "error": <code>}` and says nothing more. The bridge
ends the run's work on `400`, `401` and `409`, sends fewer events at a time
after a `413`, waits as told after a `429`, and tries anything else again, up to
30 seconds apart.

## Events

An event is `{"seq", "kind"}` with any of the texts below. The bridge numbers
them, going on from the run's last number.

| `kind` | Is | Carries |
| --- | --- | --- |
| `notice` | Something the bridge has to say: the clone, a limit reached | `title` |
| `plan` | The agent's plan as it stands | `body`: a JSON list of `{"text", "status"}`, each `pending`, `in_progress` or `completed` |
| `step` | One use of a tool | `ref`, `tool`, `status` (`pending`, `in_progress`, `completed` or `failed`), `title`, `path`; `body` says why a step was refused |
| `message` | A part of what the agent wrote | `ref` (parts of one message share it), `body` |

- **A `plan`, and a `step` with a `ref`,** are one row each in an attempt. A new
  event rewrites the row, which takes the new `seq` and keeps its `first_seq`. A
  text left out, or null, keeps what the row has.
- **A `kind` the server does not know** is stored like any other.
- **A long text is cut:** `kind` and `status` at 32 characters, `tool` at 64,
  `ref` at 200, `title` at 300, `path` at 500, `body` at 20,000.
- **An attempt keeps at most `limits.events` rows** (2,000), the number its job
  gave the bridge. Past it an event that would make a new row is not stored, but
  `stored` moves past it so the bridge drops it; a rewrite of a row it holds still
  lands, and ten more notices do. A chat's limit is per sandbox.

## Usage

| Field | Kept as |
| --- | --- |
| `cost`, as `{"amount", "currency": "USD"}` | The run's cost. Another currency is ignored. |
| `tokens_in`, `tokens_out` | The run's tokens, cached ones counted as read |
| `steps` | The tool calls of the attempt, each counted once. A coding run's only. |

Each is the attempt's total so far and replaces the last one. Anything else in
`usage` is accepted and not kept. A sync whose `steps` or `cost` is past the
attempt's limit marks the run and changes nothing else; if no result comes within
a lease, Flowline fails the run with the limit's words.

## The result

| Field | Meaning |
| --- | --- |
| `stop` | `end_turn` when the agent came to its own end; `cancelled`; a limit, `time_limit`, `step_limit` or `cost_limit`; `failed`; or the protocol's other reasons (`max_tokens`, `max_turn_requests`, `refusal`). Only `end_turn` makes the run `done`. Flowline words a limit's error itself, from the limits the attempt was claimed with. |
| `changed`, `files` | Whether files differ from the commit that was cloned, and how many |
| `summary` | The agent's last message, cut at 8,000 characters |
| `error` | What went wrong, cut at 1,000 characters |
| `push` | What came of the change: `pushed`; `declined`, a person said no; `failed`, the commit or the push did not work, or the change held a secret of the run's (the reason is in `error`); empty when nothing was to be pushed |
| `branch`, `head_sha`, `base` | With `pushed`: the branch, its commit, and the branch it was cut from, which the pull request goes into. Cut at 250 characters. |

A result with `pushed` keeps the run open while the server opens the pull request
on a thread of its own, then links it and ends the run: see
[the pull request](../concepts/coding-runs.md#the-pull-request). The push is the
bridge's, with the job's `repo.clone_token`; the pull request is the server's,
with the App's installation token, which never reaches the sandbox.

## A run's two tokens

Made when a run is claimed, put in the sandbox's job and nowhere else, and
kept by the server only as SHA-256 digests. The job's GitHub token for the
repository (`repo.clone_token`) is a third, GitHub's own, and the server keeps
nothing of it: see [the clone](../concepts/coding-runs.md#the-clone).

| Token | Held by | Opens |
| --- | --- | --- |
| The bridge's | The bridge, which the coding agent cannot read | The run API |
| The agent's | The coding agent | [`/mcp`](mcp.md#a-coding-runs-token), with the run's own task as the only one it may change |
| A chat's | The chat's agent, in place of the agent's | [`/mcp`](mcp.md#a-chats-token): the reading tools, and creating a task, moving it or setting its due date or pull request link while it answers |

Neither opens what the other does, and neither opens a walker. Both are deleted
when the run ends and when it is claimed again, and expire 15 minutes after the
run's time limit (a chat's: after its 2 hours). See [Tenancy and security](../concepts/security.md#a-coding-run-reports-on-itself-by-a-token-of-its-own).

### Testing locally

`tests/smoke/acp_gate.py` plays whole runs against these routes with the real
bridge and a scripted agent, and `exojac test bridge` covers the bridge's side
([Verification](../contributing/verification.md)). The gate's runs ask, wait,
are answered yes or no or not at all, are cancelled while they wait, lose their
sandbox while they wait, and push a branch that ends in a pull request on the
GitHub stand-in. Its sandbox host is the `fake` one, which isolates nothing: it
shows what the bridge and Flowline say to each other, not what Docker holds.
