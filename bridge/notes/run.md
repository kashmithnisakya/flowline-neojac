# run

The steps in order: clone, start the agent, open a session, send one prompt, and
report. A chat's sandbox keeps the session open instead and sends each message
the sync brings, until it has been idle for `idle_minutes`. The sync with Flowline starts before the clone, since a run's lease is 90
seconds and a clone can take longer. Only a run whose `policy` says `edit` may change
the checkout (`bridge/policy`), and a chat never does.

The job, as `claim` hands it over: `attempt`, `seq` (the run's highest stored
event), `flowline`, `tokens` (`bridge`, `agent`), `repo` (`full_name`,
`clone_url`, `clone_token`, `fresh_seconds`, `base`, `branch`; an empty `base` is the
default branch, and `clone_token`, GitHub's token for that repository alone, is empty
without a GitHub connection), `agent` (`command`, `env`, `open_env`, `sign_in`, `lend`, `ask_mode`, `session_meta`),
`prompt`, `policy` (`edit`, `mode`, `commands`) and `limits` (`minutes` and `ask_minutes`, which
may be fractions, `diff_bytes`, `events`, and `steps` and `cost_cents`, where 0 or none is no
limit). Every value in `env` is a
secret, and so is the `key` of `sign_in` (`method`, `key`); `open_env` is for what is not,
such as the model's name. `lend` (`key`, `to`, `header`, `key_env`, `base_env`) is a key the
agent never holds: the bridge opens `bridge/model`'s door with it and gives the agent a
stand-in in `key_env` and the door's address in `base_env`. A chat's job has
`chat` (`took`, `preface`, `idle_minutes`), `turn_minutes` in `limits`, tokens
`bridge` and `chat`, and a `repo` with no `clone_url` unless it reads the repository: in a
container it still holds the sandbox's `proxy_key`, which the model's door needs.

## Run.kept

The bridge's own copy of the git folder, outside the checkout.

## Run.mcp_token

The agent's token for `/mcp`: a run's "agent" one or a chat's "chat" one.

## Run.servers

Flowline's `/mcp`, with the agent's own token. The bridge's token never reaches
the agent. An agent's row in `ACP_AGENTS` allows this server by its name, so a new
name here goes there too.

## Run.heard

`ask_mode` is the mode the agent is held to: for Claude "default", in which it asks before
it acts (it starts in one where it does not), for Codex "agent-full-access", the one that
works without the sandbox of its own it can't have here. An agent that leaves its mode is
ended: what protects a run was worked out for that one.

## Run.asked

`decide` answers. Allowed is allowed once, an ask goes to a person (`ask_person`), and
anything else is refused with the step saying which rule refused it. A chat never asks.

## Run.ask_person

One ask at a time (`one_ask`): a second waits its turn, as parallel tool calls can ask.
It goes to Flowline in the sync (`Line.ask`) with only the agent's once options, then
waits for an answer to its own `ref`. With none it is refused after `ask_minutes` and
at most `ASK_SLACK_SECONDS` more: Flowline fails the run first, so that wait is for a
Flowline that cannot be reached. A cancel answers `cancelled`, as the protocol asks.

## Run.worked

The run's time, a wait for a person left out: `minutes` is for the agent's work, so a
slow answer cannot use it up. Flowline's clock leaves the wait out too (`AgentRun.waited`).

## Run.rules

The job's `policy`, or none for a chat, whose files stay as they are whatever its job says.

## Run.may_edit

Whether the clone is one the agent may write (`bridge/git`).

## Run.made_agent

`setpriv` makes the agent another user with no capabilities, so it cannot read the
job, the bridge's memory or its git folder. Its environment is built here: Claude gets a
stand-in key and the door's address, with `NO_PROXY` so it reaches the door straight,
Codex signs in with its own key (`Agent.open`), and nothing of the bridge's is.

## Run.count_tokens

What the model read counts the cached tokens too. A chat's turns add up.

## Run.open_agent

Open the model's door when the job lends a key, once, then start the agent and open its
session, in the mode its row names.

## Run.drive

Clone when the job has a `clone_url`, then one prompt, or the chat.

## Run.turn

One message of a chat, until it ends, the person stops it, Flowline closes the
chat or the turn's time runs out. An agent that does not stop when asked ends the
sandbox.

## Run.chat

The rules go before the first message only: the session keeps them. Each answer
ends with a `turn` event, so Flowline and the panel know it is over.

## Run.check_limits

After every update: a tool call past `steps`, or a cost heard at or past `cost_cents`,
names the limit and wakes `go`, which stops the run as it does at the time limit. A chat's
job has neither.

## Run.cost_over

Claude's adapter tells the cost only as its prompt ends, so the cost limit is mostly its
own (`maxBudgetUsd`, which the job's `session_meta` carries): a prompt that failed or
stopped early with the cost at the limit is reported as `cost_limit`.

## Run.stop

Asks the agent to stop and gives it 10 seconds. `go` kills one that does not. The stop is
the limit that was passed, or the time limit.

## Run.hand_over

Whether files changed comes from git: an agent can edit with a shell command, and
one that was refused everything still ends with `end_turn`.

## Run.go

Stops the run once `worked` reaches `minutes` (`keep_time`), or a limit is passed
(`check_limits`), and says which in a notice and the error (`limit_words`). Ends with 0 once Flowline has the result, whatever it says. It ends with 1 and no
result when Flowline closed the run or could not be reached: the lease runs out
then, and Flowline does the rest. A chat's `minutes` is its sandbox's life, and
reaching it is no error: the next message starts another.

## secrets_of

What is taken out of every text that leaves, in case the agent repeats its key. It
finds a secret as it is written, not one that was changed first. A lent key's stand-in
counts too, though it works only through this sandbox's door.

## made_run

Makes the stand-in for a lent key before anything reads the job's secrets.

## carry_out

Never prints the job.

## Run.wait_for

The one wait for a person, the agent's asks and the push's alike: it sends the ask with
each sync and gives the option chosen, or nothing once the run is cancelled or ended.

## Run.pr_line

Told only to a run on a pull request's head: the base sits beside it, so `git diff
base...HEAD` is the pull request's change within the 50 commits cloned.

## Run.hold

The push's ask, with the whole diff as far as `diff_bytes` lets it go. Its options are
the bridge's own, not the agent's, so Codex's work is held here too. A binary file says
its size. A follow-up's title and its yes name the pull request its commit goes onto
(`ONTO_OPTIONS`); the ids are the same, so nothing else tells them apart.

## Run.ship

After an `end_turn` with files changed, on a job that says `push`. A change that holds
a secret of the run's is never pushed: the diff's text is read by `relay.hide` and every
staged file, binary or not, by `Checkout.holds`. In `apply` mode
nothing holds the push; every role's agent is in `suggest`, so a person always does.

## limit_words

The words for a limit's stop, the same as Flowline's (`limit_words` in coding): a run's
card, its log line and its last notice say one thing.
