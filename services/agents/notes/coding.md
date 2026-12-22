# coding

The coding runs, the one kind of AI run (#195). A run starts a sandbox, and its
bridge reports through the run API (runapi.jac) for up to half an hour, so the lane
keeps nothing open: each tick reads the runs and does what is due. It holds no
lease. Two instances that claim the same run both write it, and the store refuses
the second write before that one starts anything. Nothing is started or stopped
until the write is kept, and both happen on threads of their own.

## knob

Seconds from an environment knob, never below `floor`. The gates shorten
them; a deployment keeps the defaults.

## BACKOFF_SECONDS

Retries wait one, four, then twenty times the base (`BACKOFF_STEPS`).

## finish

End a run: its status, why, and a log line when it failed.

## settle_tasks

Settle ai_state on each task whose runs this request moved.

## coding_prompt

What a run is told, in one order: the task, the step it landed on, the role's
skill file (`skill_of` in crew), then `READ_ONLY`, or `MAY_EDIT` on a run that may edit,
which no skill file can move. A role with two steps has a section for each, so the step is
named just before it.

## edits_here

Whether a run may change the checkout (#120, item 15): its step has an arrow into a step
that needs a pull request, which on the seeded line is Building alone (into In review),
and its agent's duty gives it `edit_repo`. No step name is assumed, and the arrow is the
one the task moves along once the run's pull request is linked.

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

The last part of every prompt on a step that may not edit. The bridge refuses Claude's asks and the
checkout refuses Codex's writes either way: this keeps an agent from spending its run on
them. It names commands that only read, since Codex reads files with commands alone:
told "do not run commands", its first real run read nothing (2026-12-22). The agent does
not load the repository's own instructions by itself (see ACP_AGENTS), so it is told to
read them.

## starting

A sandbox's name to "asked", "up" or "down", from the claim until a tick has seen
what came of the start. While it is "asked" the run is left alone: a start can take
longer than a lease.

## runner_setup

The job's `agent`, or an `error` a person can act on. The workspace's own key is
opened here and goes into the job alone: never onto the run, never into a log.
A chat takes its `agent` from here too.

## agent_setup

An agent's runner and model, set up by `runner_setup`.

## cannot_start

Asked again at the claim, since a run can wait in the queue for a long time.

## MAY_EDIT

The last part of an edit run's prompt. It keeps the agent off `.git` and off git itself,
since the bridge takes the change from the files. A refused step is described instead of
done, so a run whose edits wait for a person still ends with something a person can use.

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

## NO_REVIEWS

Why an old review run was closed: the review runner went in #195.

## retire_reviews

Close the reviews a workspace still had queued or running when the runner went,
once, from the old review lane's row in the shared index, and clear their tasks'
chips. A pushed filter has no OR, so each open status is its own query.

