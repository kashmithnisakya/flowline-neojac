# run

The steps in order: clone, start the agent, open a session, send one prompt, and
report. The sync with Flowline starts before the clone, since a run's lease is 90
seconds and a clone can take longer. In phase 1 a run may only read.

The job, as `claim` hands it over: `attempt`, `seq` (the run's highest stored
event), `flowline`, `tokens` (`bridge`, `agent`), `repo` (`full_name`,
`clone_url`, `clone_token`, `base`, `branch`; an empty `base` is the default
branch), `agent` (`command`, `env`, `open_env`, `ask_mode`, `session_meta`),
`prompt` and `limits` (`minutes`, which may be a fraction). Every value in `env` is a
secret; `open_env` is for what is not, such as the model's name.

## Run.kept

The bridge's own copy of the git folder, outside the checkout.

## Run.servers

Flowline's `/mcp`, with the agent's own token. The bridge's token never reaches
the agent. An agent's row in `ACP_AGENTS` allows this server by its name, so a new
name here goes there too.

## Run.heard

`ask_mode` is the mode in which the agent asks before it acts ("default" for the
Claude Agent SDK, which starts in one where it does not ask). An agent that leaves
it is ended: refusing every ask protects nothing then.

## Run.asked

Refuses every ask, and says so on the step.

## Run.made_agent

`setpriv` makes the agent another user with no capabilities, so it cannot read the
job, the bridge's memory or its git folder. Its environment is built here: the
workspace's model key is in it and nothing of the bridge's is.

## Run.count_tokens

What the model read counts the cached tokens too.

## Run.stop

Asks the agent to stop and gives it 10 seconds. `go` kills one that does not.

## Run.hand_over

Whether files changed comes from git: an agent can edit with a shell command, and
one that was refused everything still ends with `end_turn`.

## Run.go

Ends with 0 once Flowline has the result, whatever it says. It ends with 1 and no
result when Flowline closed the run or could not be reached: the lease runs out
then, and Flowline does the rest.

## secrets_of

What is taken out of every text that leaves, in case the agent repeats its key. It
finds a secret as it is written, not one that was changed first.

## carry_out

Never prints the job.
