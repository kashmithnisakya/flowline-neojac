# agents

Whether the workspace's agents have started, and its runs: a task's, the Agents page's,
and a retry or a cancel. A run hangs under the AgentRuns box, so every jid-addressed write
resolves the row and checks owned() first. A retry or a cancel moves the run's
own status; the coding lane (coding.jac) does the rest.

## ATTENTION_DAYS

How far back "needs a look" reaches on the AI page.

## read_ai

Whether the agents have started (`agents_started`) and since when, and the agents to
tell a person about once (`came_on`).

## came_on

The role agents that were off when agents became always on (#222), by name, in the
roles' order. `Agent.enabled` is read for this and for nothing else.

## GetAiSettings.reports

Whether the workspace's agents have started, for the Agents page. `came_on` names the
agents that were off before agents were always on, until `SeenAlwaysOn`.

## SeenAlwaysOn

A person has read that the agents in `came_on` run now, so it is never said again.

## ListRuns.task_id

One task's runs, newest first. A task holds a few, so the list is whole.

## attention_runs

The runs that want a person's eye: waiting for an answer, first, then failed or sent back
lately.

## ListAgentRuns.attention

The workspace's runs, newest first, a page at a time, for the AI page.
`attention` narrows it to what failed or asked for changes in the last two
weeks. A deleted task keeps its runs, with an empty title.

## find_run.run_id

Lookup base: resolve the jid once, verify the workspace owns it, then
visit. Resolution is NOT authorization.

## settle_run_task

Settle the run's task after a retry or a cancel moved the run.

## RetryRun.retry

Queue a coding run that failed, was skipped or was cancelled again. Refused
while the agents are stopped, and for a review from before #195, which
cannot run again. The retry starts with no ask and a clock of its own.

## CancelRun.cancel

Cancel a run that is queued, running or waiting. Such a coding run stops when its
sandbox does, which answers an open ask `cancelled`.

## AnswerPermission.answer

A person's choice for the ask a run waits on, kept until the bridge takes it (the
next sync). Refused for another `ref` (a card for an earlier ask), a second answer
(two people at once), after `ask_until` and for an option the agent did not offer.
No MCP tool answers an ask: a run's own token opens `/mcp`, so the agent could
answer itself.

## with_answer

A whole new `RunAsk`, as a stored node's object is written whole.
