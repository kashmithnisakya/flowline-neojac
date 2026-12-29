# sync

Both routes are in `services/agents/runapi`. A call waits on the network, so it
runs on a thread of its own.

## post_text

The thread is given strings and gives back a tuple: exojac lets no thread reach
the `Line` or a dict another task could change (E1308).

## Stay

A redirect is an answer like any other. Following one would carry the token to
another address.

## Line.gone

Set on 400, 401 and 409: nothing the bridge could send would be taken, so it stops
the agent and ends.

## Line.took

A chat's: the number of the last message the bridge was handed, sent on every sync
so Flowline stops offering it. It starts at the last one answered, from the job.

## Line.ready

A chat's agent has its session open. Flowline shows "Starting the agent" until it
hears this.

## Line.halt

The last message the person stopped. A turn on it or before it is cancelled.

## Line.slow_down

Anything else is tried again, with longer waits. A body that is too large is sent
again with half the events.

## Line.ask

The ask a person must answer, sent with every sync until it is settled, then left
out: that is how Flowline learns it is settled. One at a time (`Run.ask_person`).

## Line.heard

What a sync's reply asks: a message to answer, one to stop, or the end. A message
it already took is not taken again. An answer counts only for the open ask's `ref`.
A `repo_token` replaces the one git holds and is hidden from then on (#231).

## Line.git_token

GitHub's token for the repository, kept for git. Past `fresh_after` seconds from
`git_since` (the clone's, by the bridge's own clock) every sync asks for a fresh one
(`fresh_token`) until one comes, since GitHub's lasts an hour.

## Line.hurry

Sync now rather than at the next 2 seconds: when the agent is ready and when a
turn ends, so its last words and the next message do not wait.

## Line.next_prompt

The next message, or None once the chat has been idle for `seconds`, cancelled
or closed.

## Line.finish

The events that are left, then the result.
