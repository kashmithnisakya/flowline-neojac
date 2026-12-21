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

## why_not

Why nothing is queued for this agent, as the log line says it, or "". A project
with several repositories and no main one says so, since that is what to set. Once
the day's tokens are used a landing queues nothing, as the page's bar says; a run
that was already waiting then is skipped when its turn comes (`coding.cannot_start`).

## queue_agents

Queue every coding agent that wakes on `step` for `t`. Returns the move's log-line
tail: what was queued, or why nothing was. An agent with a run already open on the task
queues nothing more. Until a person starts the agents it says nothing: a workspace that
never uses them would read it on every move.
