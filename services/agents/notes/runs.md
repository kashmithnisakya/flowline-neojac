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

The repository a coding run works in: the task's own, else the project's when it has
exactly one, else the agent's. Only one the workspace still has connected. A task
from a repository that was removed gets none, never another one's code.

## why_not

Why nothing is queued for this agent, as the log line says it, or "".

## queue_agents

Queue every enabled coding agent that wakes on `step` for `t`. Returns the move's
log-line tail: what was queued, or why nothing was. An agent with a run already
open on the task queues nothing more.
