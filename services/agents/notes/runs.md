# runs

Queuing a role's AI responsibilities, and the agents, when a task lands on a step.
A queued run is an AgentRun node, written in the move's own commit. The workspace
is noted in the shared index under the run's lane, and the runner finds it there:
runner.jac takes the reviews, coding.jac the coding runs.

## CODING

A coding run's `kind`, its `key` and its lane. A review's kind and lane are empty.

## unit_key

What a run is recorded under: a responsibility's key, "implement" for an agent
that writes code, or "code_review" for any other. An agent with the tools for both
writes code.

## run_repo

The repository a coding run works in: the task's own, else the project's when it has
exactly one, else the agent's. Only one the workspace still has connected. A task
from a repository that was removed gets none, never another one's code.

## why_not

Why nothing is queued for this one, as the log line says it, or "".

## pr_of

The task's linked pull request as [repo, number], or [] when it has none.
The URL is what people paste; pr_number and gh_repo are what the sync set.

## note_queued

Tell the runner this workspace has queued runs. The row is the root's jid;
the runner drops it once nothing is left to run there.

## queue_responsibilities

Queue every enabled responsibility of the role that owns `step` for `t`, and every
agent that wakes there. New commits on a pull request wake no agent that writes code.
Returns the move's log-line tail: what was queued, or why nothing was. A
queued run reads the newest commit when it runs, so it is never doubled; a
`fresh_commit` (new commits on the PR) queues behind a running one, which
is reviewing the commit before.
