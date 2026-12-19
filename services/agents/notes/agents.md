# agents

The workspace's AI switch and its runs: a task's, the AI page's, and a retry or
a cancel. A run hangs under the AgentRuns box, so every jid-addressed write
resolves the row and checks owned() first. A retry or a cancel moves the run's
own status; the coding lane (coding.jac) does the rest.

## ATTENTION_DAYS

How far back "needs a look" reaches on the AI page.

## read_ai

The workspace's AI switch, and when it was last turned on.

## GetAiSettings.reports

The workspace's AI switch, for the AI page.

## SetAiEnabled.enabled

Turn the workspace's AI on or off. Off stops new runs from being
queued; runs already queued are left to the queue.

## ListRuns.task_id

One task's runs, newest first. A task holds a few, so the list is whole.

## attention_runs

The runs that want a person's eye: failed, or sent back, lately.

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
while the workspace's AI is off, and for a review from before #195, which
cannot run again.

## CancelRun.cancel

Cancel a run that is queued or running. A running coding run stops when its
sandbox does.
