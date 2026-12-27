# runs

Queuing the coding agents that wake on a step when a task lands there. A queued
run is an AgentRun node, written in the move's own commit, and the workspace is
noted in the shared index under the coding lane, where coding.jac finds it.

## CODING

A coding run's `kind`, its `key` and its lane. A review from before #195 has an
empty kind and lane.

## catalogue_name

What a run is called in a log line, by its key (RUN_NAMES).

## run_repo

The repository a coding run works in: the task's own, else the project's
(`repo_of_project`: its only one, or its main one), else the one saved on the agent
before a project could name its own (#222). Only one the workspace still has
connected. A task from a repository that was removed gets none, never another one's
code.

## after_merge

Whether a merge leads into the step: an arrow into it fires on `pr_merged`. On the
seeded line that is Final check alone.

## edit_spent

Whether a step a merge leads into has had its one edit for this task (#276, phase 4):
a project that does not run on its own never gives it one, so Final check reads only
there as before, and on one that does, a run of the task on that step pushed. `run_id`
is the run asking, whose own last attempt does not count.

## edits_on

Whether a run on `step_id` may change the checkout (#120, item 15): the step has an arrow
into a step that needs a pull request (on the seeded line Building, and Final check by
its way back to In review), the agent's duty gives it `edit_repo`, and the step's edit is
not spent (`edit_spent`). No step name is assumed, and the arrow is the one the task
moves along once the run's pull request is linked.

## contents_short

The workspace's GitHub connection is ok and known to hold Contents read or none, so an
edit run would be refused its token. Unknown (`""`) is not short: the mint decides.

## why_not

Why nothing is queued for this agent, as the log line says it, or "". A project
with several repositories and no main one says so, since that is what to set. Once
the day's tokens are used a landing queues nothing, as the page's bar says; a run
that was already waiting then is skipped when its turn comes (`coding.cannot_start`).
An edit run on a connection short of Contents write is not queued either (#231).

## queue_agents

Queue every coding agent that wakes on `step` for `t`. Returns the move's log-line
tail: what was queued, or why nothing was. An agent with a run already open on the task
queues nothing more. Until a person starts the agents it says nothing: a workspace that
never uses them would read it on every move.

## open_pull_of

The task's open pull request in this repository, or 0. A run on one works on its head.
An edit run on one pushes only as a follow-up, onto a pull request Flowline opened.
`pr_state` empty counts as open, since a pasted link carries no state.

## BRANCH_PREFIX

The start of every branch a run pushes. A pull request on another branch is not
Flowline's, so no follow-up pushes onto it.

## pull_branch

The branch a run of this task pushed and opened pull request `number` from, or "".

## follow_up_of

Which follow-up a run queued now would be (#121): 0 off an edit step or on a pull request
Flowline did not open, else one more than the most a run on it has been. Every queued
round counts, cancelled or failed too, so a person who keeps moving the task back reaches
the cap as a review would.

## rounds_used

The log's words when `RUN_LIMITS["rounds"]` follow-ups are used up.

## pushed_head

The commit Flowline last pushed to the pull request: what its review read, so what a
merge names (#276). Empty for a pull request someone else opened, which Flowline does not
merge.

## rounds_over

The words of `rounds_used` when a move onto `onto` would want a follow-up past the
limit, else nothing: a verdict that would send the task back for a round no run takes
keeps it where it is instead.
