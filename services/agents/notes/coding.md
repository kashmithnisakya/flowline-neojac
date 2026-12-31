# coding

The coding runs, the one kind of AI run (#195). A run starts a sandbox, and its
bridge reports through the run API (runapi.jac) for up to half an hour, so the lane
keeps nothing open: each tick reads the runs and does what is due. It holds no
lease. Two instances that claim the same run both write it, and the store refuses
the second write before that one starts anything. Nothing is started or stopped
until the write is kept, and both happen on threads of their own.

## BACKOFF_SECONDS

Retries wait one, four, then twenty times the base (`BACKOFF_STEPS`).

## finish

End a run: its status, why, and a log line when it failed. An open ask goes with it.

## settle_tasks

Settle ai_state on each task whose runs this request moved.

## coding_prompt

What a run is told, in one order: the task, the step it landed on, the role's
skill file (`skill_of` in crew), then `READ_ONLY`, or `MAY_EDIT` on a run that may edit,
which no skill file can move. A role with two steps has a section for each, so the step is
named just before it.

## edits_here

Whether a run may change the checkout: `edits_on` in runs, which `why_not` asks too,
told the run so that a retry of the run that pushed may push again.

## RUN_SECONDS

How long the agent may work, and how long a run may go without a sync. The gates
shorten both.

## STEPS

The tool calls one attempt may make (#233). Both agents report them, so it holds Codex,
which reports no cost, as well as Claude. The bridge counts each tool call once.

## COST_CENTS

What one attempt may spend, on an agent with a `budget_path` (Claude). Its adapter reports
the cost only when the prompt ends, so the limit goes to it as `maxBudgetUsd` and the SDK
stops itself; the bridge names the stop. The last model call can take it a little over.

## EVENTS_CAP

The rows one attempt keeps, which the job hands the bridge as `limits.events` too, so both
sides cut at the one number.

## SANDBOXES

The sandboxes the whole server runs at once, coding runs and chats together. The default
is the machine's memory over `memory_mb`, at least one: on Docker Desktop the VM has less
than the machine, so set `FLOWLINE_SANDBOXES_AT_ONCE` there.

## LATE_SECONDS

The bridge ends a run at its time limit. This much later the tick does it instead.

## ASK_SECONDS

How long a person has to answer the agent (`ask_until`). The wait is left out of
`RUN_SECONDS` here and in the bridge (`AgentRun.waited`), so an answer that comes late
still leaves the agent its time. The gates shorten it.

## NO_ANSWER

Why a run fails when its `ask_until` passes: in the run's error and its task's log.

## TOKEN_SECONDS

How long a run's tokens outlive its time limit: the start of a sandbox, and the ten
minutes the bridge tries to hand in its result. Each new ask pushes them on by its
window (`keep_ask` in `services/agents/runapi`).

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

## Starts

What the start threads tell the tick, in four fields read and written only
inside `with STARTS as held` (E1308: no thread may reach a plain module dict).
The fields follow.

## STARTS

The one `Starts` the tick and every start thread share.

### starting

A sandbox's name to "asked", "up" or "down", from the claim until a tick has seen
what came of the start. While it is "asked" the run is left alone: a start can take
longer than a lease. "refused" is a write token GitHub would not give (#231), which
skips the run; "down" with a `why` in `token_news` is GitHub not answering.

### token_news

What a start learned of the installation's Contents and why a token failed, for the
tick that sees the start (`learn_contents`, `watch_run`). Kept beside `starting`,
since the start's thread has no store to write to.

### fresh

A fresh token minted for a sandbox, handed over by its next sync once (`fresh_token`).
`minting` stamps when one was asked for, so a bridge that asks every 2 seconds starts
one mint a `FRESH_GAP`; a mint that lands after its attempt ended is dropped.

## FRESH_SECONDS

When the bridge asks for a fresh repository token: 45 minutes, inside GitHub's hour.
The clock is the bridge's own, from the clone, so a restarted server loses nothing.

## token_ask

What `start_run` mints for: the installation, the repository and whether to write.
Empty without a connection that is ok, and then the clone carries no token, as before.

## learn_contents

GitHub's answer kept on the connection. A refusal and a write token are exact; a read
token says only "at least read", so it never lowers a stored "write".

## runner_setup

The job's `agent`, or an `error` a person can act on. The workspace's own key is
opened here and goes into the job alone: never onto the run, never into a log.
A chat takes its `agent` from here too. An agent whose row names a `base_env` (Claude)
is lent its key (`lend`): the bridge holds it and the agent gets a stand-in. Codex
signs in with it (`sign_in`).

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
that was settled instead. The new tokens shut out whatever an earlier attempt left
running. Whether the attempt may edit is kept on the run (`may_edit`) as well as sent
in the job. An edit run on a connection known to be short of Contents write is skipped
here, before a sandbox starts; the repository token itself is minted by `start_run`,
since the tick never calls GitHub. The job says `push` only for an edit run with a
GitHub connection on a task with no open pull request in that repository, and names
the pull request (`pr_number`) for a run on one. A follow-up (`follow_up`) is the
exception: it pushes onto the pull request's own branch, and a pull request that closed
since it was queued makes it a plain run again.

## start_run

Mints the repository token on its own thread, then starts the sandbox. A write token
GitHub refuses ends the start there ("refused"); a read token that fails is no reason
to stop, since a public repository clones without one. A job that pushes is given the
App's bot as its commit author here, which may ask GitHub for the bot's id once. A
follow-up's prompt gets the review here too (`review_notes`), on the same thread.

## mint_fresh

A fresh token's mint, on a thread of its own. Nothing is kept when it fails: the bridge
asks again a `FRESH_GAP` later, while the token it has still lasts a quarter hour.

## fresh_token

What `take_sync` hands a bridge that asked: a minted token once, else None while one
is minted. A cancelled run is given none.

## with_budget

A copy of the agent's session settings with the cost limit in dollars at `path`, built
one level at a time: a nested dict given to a typed local is a copy in an exojac 0.8
build, so a walk down a chain of locals wrote to nothing and no run was told its limit.

## limit_words

Flowline's words for a limit's stop, naming the limit this attempt was claimed with, the
same words the bridge says. A run claimed before the limits gets them without a number.

## passed_limit

The step or cost limit a run's last sync is past, or "". The time limit has its own check.

## end_run

The one way a run ends. What an attempt spent counts against the day's tokens, once,
for a waiting run as for a running one.

## settle_run

Done is the agent's own normal end, whether or not it changed anything, even when a
sync saw it go past a limit as it finished. A limit's stop fails with Flowline's words. A run that
somebody cancelled ends cancelled, even when it finished first. A pushed branch hands
over to `follow_push`, and False means nothing was written this tick. A follow-up's
push has its pull request already, so it links at once and moves the task along.

## follow_push

The run stays open while a thread opens its pull request (`services.agents.pulls`):
asked, it waits; opened, it links and ends done even if a cancel came meanwhile, since
the pull request exists; failed, it asks again after the wait, three times in all. The
outcome is in this instance's memory, so a restart asks again, and GitHub's 422 for the
head finds the one already open.

## FOLLOW_UP

What a follow-up is told before the review. The last sentence holds a reviewer's words to
the code: they come from GitHub, so they never outrank the rules above them.

## review_words

The prompt's review section: what reviewers with write access said, or why there is none.

## what_came

The log's words for a run that ended done: what changed, and why it was not pushed
when it could have been.

## COMMIT_NOTE

The commit message's second paragraph, under the task's title.

## lose_run

A sandbox that could not start or went quiet: another try later, up to three. A run
that reported a failure is not tried again, since that would spend the key again. A
new attempt starts with no ask: the agent asks again.

## watch_run

What is due for a running or waiting run, and whether anything was written. A run whose
task is gone is cancelled. A waiting run fails once its `ask_until` passes with no answer,
even in a restarted server's first lease (the bridge has nothing to say about a deadline),
and its own clock stands still until then. An answer given in time is never late: the
bridge takes it at its next sync.

## sandboxes_up

The sandboxes the store says are up across the server: every open coding run and every
running chat of the workspaces in the two queues. A run or a chat that holds a sandbox
keeps its workspace queued, so none is missed, and the store outlives a restart.

## server_room

What is left of `SANDBOXES` this tick. `free` is the tick's own count: read from the store
once, at the first claim the tick wants to make, and lowered by each sandbox it starts.

## tend

One workspace. It claims no more than the server has room for, and a claim marks the
workspace served, so the next workspace in the queue comes first next time. The sandbox of every attempt that is over is stopped, even when its
bridge has ended: a restart of the server loses the watch that tidies up after it. A
waiting run is watched and holds its sandbox's room like a running one, and keeps its
workspace in the queue. So does a run with GitHub writes left (`due_posts`), which the
tick writes back and asks for again, starting their threads once it has committed.

## run_coding_agents

FLOWLINE_AGENTS_PAUSED=1 stops new runs here too. Runs already going are settled.

## NO_REVIEWS

Why an old review run was closed: the review runner went in #195.

## retire_reviews

Close the reviews a workspace still had queued or running when the runner went,
once, from the old review lane's row in the shared index, and clear their tasks'
chips. A pushed filter has no OR, so each open status is its own query.

