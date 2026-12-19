# AI switch and runs

The workspace's AI switch and the runs of its [AI agents](ai-agents.md): a
task's, the AI page's, and a retry or a cancel. Source:
`services/agents/agents.jac`.
{ .fl-lede }

!!! info "How a run starts"

    A move that lands a task on a step queues a
    [coding run](../concepts/coding-runs.md) for each switched-on coding agent
    that wakes on that step and project (`services/agents/runs.jac`): one
    active run per task and agent, only while the workspace's AI is on, only
    on a server with a sandbox host and a repository for the task, within
    `AGENT_LIMITS.daily_runs`. The move's log line says what was queued or why
    nothing was. A pull request's new commits queue nothing.

    Flowline no longer reviews pull requests itself: AI responsibilities, the
    review runner and the review engine were removed in
    [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).
    A review run from before stays listed as history; the first pass of the
    coding lane cancels one that was still open, with "Reviews no longer run."

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Settings

::: walker GetAiSettings h3

**Reports** one [`AiSettings`](types.md#aisettings): whether AI is on and
since when.

::: walker SetAiEnabled h3

The switch is off in a new workspace. Turning it on stamps `enabled_at`;
turning it off keeps the last stamp.

**Reports** `{"ok": true, "enabled", "enabled_at"}`.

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
show. The [run API](run-api.md#events) writes them and lists their kinds. An
old review has none, so it reads empty.

**Reports** one [`RunEventPage`](types.md#runeventpage). **Refuses** `not_found`
for an unknown or foreign run. Never cached.

::: walker RetryRun h3

Queues a `failed`, `skipped` or `cancelled` coding run again, clearing its
error. It goes on counting its attempts, so the events of its earlier attempts
stay apart, and gets three new tries.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_retryable` (a run that is not over, or an old review),
`ai_off` while the switch is off, or `not_found`.

::: walker CancelRun h3

Cancels a `queued` or `running` run. A running coding run is asked to stop: it
reads `running` with `cancel` true until its sandbox has ended, a few seconds as a
rule and about 90 when the sandbox no longer answers.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_cancellable` or `not_found`.
