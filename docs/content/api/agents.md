# Agents' state and runs

Whether the workspace's [AI agents](ai-agents.md) have started, and their runs: a
task's, the Agents page's, and a retry or a cancel. Source:
`services/agents/agents.jac`.
{ .fl-lede }

!!! info "How a run starts"

    A move that lands a task on a step queues a
    [coding run](../concepts/coding-runs.md) for each agent that wakes on that
    step and project (`services/agents/runs.jac`): one active run per task and
    agent, once the workspace has [started its agents](ai-agents.md#startagents),
    only on a server with a sandbox host, with a repository for the task and a key
    its maker accepts, and within the day's runs and tokens. The move's log line
    says what was queued or why nothing was; before the agents start it says
    nothing. A pull request's new commits queue nothing.

    Flowline no longer reviews pull requests itself: AI responsibilities, the
    review runner and the review engine were removed in
    [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).
    A review run from before stays listed as history; the first pass of the
    coding lane cancels one that was still open, with "Reviews no longer run."

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Settings

::: walker GetAiSettings h3

**Reports** one [`AiSettings`](types.md#aisettings). `enabled` is true once a
person has pressed Start agents and while a key is saved; `enabled_at` is when
that was. `came_on` names the agents that had a switch before
[#222](https://github.com/kashmithnisakya/flowline-neojac/issues/222), were off in
a workspace whose AI was on, and run now. The Agents page tells it once. `paused`
is Pause all agents, set by `PauseAgents`.

::: walker PauseAgents h3

Pause all agents, on the Agents page's header, for this workspace alone. While
`paused` is true the coding lane claims none of its queued runs: they wait in the
queue, and a run already going goes on to its end (Cancel stops one). `false`
resumes. The chat is not paused. `FLOWLINE_AGENTS_PAUSED=1` still pauses every
workspace on the server.

**Reports** the [`AiSettings`](types.md#aisettings) after the change, with
`paused`.

::: walker SeenAlwaysOn h3

A person has read that note, so `came_on` is empty from now on.

**Reports** `{"ok": true}`.

## Runs

::: walker ListRuns h3

**Reports** one list of [`AgentRunView`](types.md#agentrunview), newest
first. A task has a few runs, so the list is not paged. An unknown or foreign
task reads empty. Never cached.

::: walker ListAgentRuns h3

What the Agents page's Activity shows. `page` and `page_size` page the workspace's runs, newest
first, each with the title and project of the task it ran on (a deleted task
leaves its run, with an empty title). `attention` narrows it to the runs waiting for a
person's answer, first, then what failed or requested changes in the last two weeks.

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
`stopped` while the agents have not started, or `not_found`.

::: walker CancelRun h3

Cancels a `queued`, `running` or `waiting` run. Such a coding run is asked to
stop: it reads its status with `cancel` true until its sandbox has ended, a few
seconds as a rule and about 90 when the sandbox no longer answers. An ask it was
waiting on is answered `cancelled`.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_cancellable` or `not_found`.

::: walker AnswerPermission h3

A person's answer to what a `waiting` coding run asks: `ref` names the ask (the
run view's `ask.ref`) and `option` the id of one of its `ask.options`. Flowline
keeps the choice, the run's bridge takes it at its next sync (about 2 seconds),
and the run reads `running` again once the agent has its answer. Only the agent's
once options are offered, so a yes is for that step alone. No MCP tool answers an
ask.

**Reports** `{"ok": true, "run": `[`AgentRunView`](types.md#agentrunview)`}`.
**Refuses** `not_waiting` (the run waits on nothing), `other_ask` (it has asked
something else since), `answered` (someone already did), `late` (its `ask_until`
has passed), `bad_option`, or `not_found`.
