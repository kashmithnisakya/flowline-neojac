# AI responsibilities

A role can carry AI responsibilities, such as code review, that run when a
task enters one of the role's steps. These walkers manage the responsibilities,
the workspace's AI switch and a task's runs. Source:
`services/agents/agents.jac`.
{ .fl-lede }

!!! info "How a run starts"

    A move that lands a task on one of a role's steps queues a run for each
    of the role's enabled responsibilities (`services/agents/runs.jac`): one
    active run per task and responsibility, only while the workspace's AI is
    on, only for a task with a linked pull request, within
    `AGENT_LIMITS.daily_runs`. The move's log line says what was queued or
    why nothing was.

    The runner (`services/agents/runner.jac`, a scheduled function) then
    claims due runs for each workspace with queued work, asks the review
    engine (`review/`) for them, and writes the result on the run and the
    task's log. A GitHub 5xx or a review engine that does not answer is retried with
    backoff, up to `AGENT_LIMITS.max_attempts`; a 403 or a closed PR is not.
    A commit already reviewed by the same responsibility is skipped.

    The review is posted on the pull request as one GitHub review on the
    reviewed commit, with inline comments on the lines the findings name. In
    request-changes mode, a review with a blocking finding is posted as
    `REQUEST_CHANGES` and sends the task back along its step's "changes
    requested" arrow, if the task is still on the step the run was queued for.

    New commits on the linked pull request (a `synchronize` delivery) queue
    the task's responsibilities again while it stays on the step. A queued run
    reads the newest commit when it runs; one already running on the commit
    before gets a new run queued behind it; a commit already reviewed is
    skipped. The PR must be linked to the task the way the GitHub sync links
    one (the PR's body closes the task's issue).

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Settings

::: walker ListResponsibilities h3

**Reports** one [`AiSettings`](types.md#aisettings): the switch and every
role's responsibilities. With no roles, an empty list. Cached by the browser
for up to 60 s.

::: walker SetAiEnabled h3

The switch is off in a new workspace. Turning it on stamps `enabled_at`;
turning it off keeps the last stamp.

**Reports** `{"ok": true, "enabled", "enabled_at"}`.

## Responsibilities

::: walker SaveResponsibility h3

With an empty `responsibility_id`, saves the role's responsibility with this
`key`, creating it if the role has none, so a role holds one of each.
Otherwise updates the addressed responsibility, whose key cannot change.
`on_steps` keeps each id that names a step of this workspace, once; anything
else is dropped.

**Reports** `{"ok": true, "responsibility": `[`ResponsibilityView`](types.md#responsibilityview)`}`.
**Refuses** `unknown_key` (not in `AI_RESPONSIBILITIES`), `bad_mode` (not
one of the key's modes), `too_long` (instructions over
`AGENT_LIMITS.max_instructions`), `bad_model`, `key_fixed`, or `not_found`
for an unknown or foreign role or responsibility.

!!! warning "Send the whole responsibility"

    A save writes every field it is sent, like `UpdateTask`, so omitting
    `on_steps` or `instructions` clears them.

::: walker DeleteResponsibility h3

Past runs of the responsibility stay, as history. Deleting a role
(`DeleteRole`) deletes its responsibilities too.

**Reports** `{"ok": true, "deleted": <id>}`. **Refuses** `not_found`.

## Runs

::: walker ListRuns h3

**Reports** one list of [`AgentRunView`](types.md#agentrunview), newest
first. A task has a few runs, so the list is not paged. An unknown or foreign
task reads empty. Never cached.

::: walker ListAgentRuns h3

What the AI page shows. `page` and `page_size` page the workspace's runs, newest
first, each with the title and project of the task it ran on (a deleted task
leaves its run, with an empty title). `attention` narrows it to what failed or
requested changes in the last two weeks.

**Reports** one [`AgentRunPage`](types.md#agentrunpage), which also carries
today's run count and the daily limit. Never cached.

::: walker ListRunEvents h3

What a coding run did, in order, a page at a time: the events numbered after
`after` (0 for the start), up to `page_size` of them (100, at most 500). Ask
next after the `last_seq` it reports. A plan or a step that changes takes a new
`seq`, so the same row comes again; its `first_seq` stays, and is the order to
show. The [run API](#run-api) writes them. A review has none, so it reads empty.

**Reports** one [`RunEventPage`](types.md#runeventpage). **Refuses** `not_found`
for an unknown or foreign run. Never cached.

::: walker RetryRun h3

Queues a `failed`, `skipped` or `cancelled` run again, clearing its error. A
review counts its attempts from zero again. A coding run goes on counting, so the
events of its earlier attempts stay apart, and gets three new tries.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_retryable`, `ai_off` while the switch is off, or `not_found`.

::: walker CancelRun h3

Cancels a `queued` or `running` run. A running coding run is asked to stop: it
reads `running` with `cancel` true until its sandbox has ended, a few seconds as a
rule.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_cancellable` or `not_found`.

## Run API

How a coding run's sandbox reports back. A program in the sandbox, the bridge,
calls these two routes with a token made for that one run. A server with no
sandbox host starts none, so nobody holds such a token there. Source:
`services/agents/runapi.jac`.

| Route | Sends | Answers |
| --- | --- | --- |
| `POST /agent-runs/sync` | `attempt`, and any of `events` and `usage` | `{"ok": true, "stored", "cancel", "answer"}` |
| `POST /agent-runs/result` | `attempt`, `stop`, and any of `changed`, `branch`, `head_sha`, `files`, `summary`, `error` and `usage` | `{"ok": true}` |

- **An event** is `{"seq", "kind"}` with any of `ref`, `tool`, `status`,
  `title`, `path` and `body`. The bridge numbers them, going on from the run's
  last number. `stored` is the highest number the run holds, and an event at or
  under it is skipped, so a sync can be sent again.
- **A `plan`, and a `step` with a `ref`,** rewrite their own row of the attempt.
  A text left out, or null, keeps what the row has.
- **`usage`** keeps `cost` (`{"amount", "currency": "USD"}`), `tokens_in` and
  `tokens_out` on the run, as last reported.
- **`cancel`** is true once someone cancels the run. `answer` is always null for
  now.
- **The first result of an attempt stands.** It is held on the run, and the
  server settles it within seconds.
- **A long text is cut:** a title at 300 characters, a body at 20,000, a
  summary at 8,000.

| Status | `error` | When |
| --- | --- | --- |
| 400 | `bad_body`, `bad_events`, `bad_result` | Not a JSON object, an event without a `kind` or a whole `seq` from 1 up, or a result without a `stop`. Nothing is stored. |
| 401 | `bad_token` | No token, or one that is unknown, expired or not the bridge's |
| 409 | `stale` | `attempt` is not the run's current one, or the run is not open |
| 413 | `too_large` | The body is over 1 MiB |
| 429 | `too_many` | Over 120 calls a minute with one token. `Retry-After` says how long. |

## Review service

::: walker CheckReviewService h3

Asks the review engine (`review/`, part of the server's own program) whether
it answers.

**Reports** `{"ok": true, "ms"}` when it answers. **Refuses** `unavailable`
when it does not (still starting, or down); the reason goes to the server
log only.
