# coding

The coding runs' half of the AI runner. A review is asked and answered inside one
thread. A coding run starts a sandbox, and its bridge reports through the run API
(runapi.jac) for up to half an hour, so this half keeps nothing open: each tick
reads the runs and does what is due. It holds no lease, and shares none with the
reviews. Two instances that claim the same run both write it, and the store refuses
the second write before that one starts anything. Nothing is started or stopped
until the write is kept, and both happen on threads of their own.

## RUN_SECONDS

How long the agent may work, and how long a run may go without a sync. The gates
shorten both.

## LATE_SECONDS

The bridge ends a run at its time limit. This much later the tick does it instead.

## TOKEN_SECONDS

How long a run's tokens outlive its time limit: the start of a sandbox, and the ten
minutes the bridge tries to hand in its result.

## UP_SINCE

A Flowline that was down for longer than a lease finds every lease lapsed, while
the bridges are still trying to reach it. They get one lease to come back.

## READ_ONLY

The last part of every prompt in this phase. The bridge refuses the asks either
way: this keeps an agent from spending its run on them. The agent does not load the
repository's own instructions by itself (see ACP_AGENTS), so it is told to read them.

## starting

A sandbox's name to "asked", "up" or "down", from the claim until a tick has seen
what came of the start. While it is "asked" the run is left alone: a start can take
longer than a lease.

## agent_setup

The job's `agent`, or an `error` a person can act on. The workspace's own key is
opened here and goes into the job alone: never onto the run, never into a log.

## cannot_start

Asked again at the claim, since a run can wait in the queue for a long time.

## claim_run

The job for the bridge (bridge/notes/run.md says what it reads), or {} for a run
that was settled instead. The clone needs no token in this phase, so only a public
repository works. The new tokens shut out whatever an earlier attempt left running.

## end_run

The one way a run ends. What an attempt spent counts against the day's tokens, once.

## settle_run

Done is the agent's own normal end, whether or not it changed anything. A run that
somebody cancelled ends cancelled, even when it finished first.

## lose_run

A sandbox that could not start or went quiet: another try later, up to three. A run
that reported a failure is not tried again, since that would spend the key again.

## watch_run

What is due for a running run, and whether anything was written. A run whose task is
gone is cancelled.

## tend

One workspace. The sandbox of every attempt that is over is stopped, even when its
bridge has ended: a restart of the server loses the watch that tidies up after it.

## run_coding_agents

FLOWLINE_AGENTS_PAUSED=1 stops new runs here too. Runs already going are settled.
