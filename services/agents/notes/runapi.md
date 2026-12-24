# runapi

How a coding run's or a chat's bridge reaches Flowline: it calls out, and
nothing calls in. The caller holds no account, so `root` raises here: the
workspace comes from the token. Neither route waits on GitHub, a model or a sandbox, since a
route runs on the thread that accepts requests.

## RUN_CALLS_PER_MINUTE

For each token. The bridge syncs every 2 seconds, which is 30 a minute.

## turned_away

A refusal, as {"ok": false, "error"}. It names no reason beyond the code.

## keep_usage

The cost in USD and the tokens, as this attempt last reported them. A usage
with no cost yet keeps the last one. The context in use and its size are not
kept: nothing reads them. A field is written only when it changed, so a quiet
sync writes nothing.

## keep_steps

The tool calls the bridge counted, written only when the count moved.

## note_limit

The first sync past a step or cost limit marks the run (`limit_passed`) and nothing else:
the bridge stops it, and the tick fails it only if it goes on (`watch_run`). It writes
once, so a quiet sync still writes nothing.

## renew_lease

Push the run's lease out, once less than half of it is left, so a sync with
nothing new writes nothing. A cancelled run's lease is left to run out, so a bridge
that does not stop is stopped.

## with_run

What both routes check, in order: the size (413), the bridge's token (401), its
call limit (429), the body (400), then that the run is this workspace's, open,
and on the `attempt` that is asking (409). The token names a run or a chat, and
each has its own `act`. An exception is let out on purpose: the runtime keeps
nothing of a call that raises, and the bridge sends it again.

## take_sync

Store the events and the usage, renew the lease, and say how far the run has
been stored, whether a person cancelled it, and their answer to its question.
The status moves here alone: an ask turns the run `waiting`, and the first sync
without it turns it `running` again, so an answer whose sandbox died never reads as
running.

`fresh_token` from the bridge (its repository token is past the job's
`fresh_seconds`) is answered by `repo_token`: a fresh one once it is minted, null
before then, and none for a run being cancelled (#231).

## keep_ask

Written only when the `ref` is new, since the bridge sends its open ask every 2
seconds and a quiet sync writes nothing. Each wait is added to `AgentRun.waited`.

## good_ask

A malformed ask is a `400`, which ends the bridge, as a malformed event does.

## take_result

Hold what the run came to until a tick settles it. The first result of an
attempt stands, so a result sent twice changes nothing.

## ended_turns

A `turn` event ends the answer to the message its `ref` numbers. It may come
twice, when a reply was lost, so only a later number moves `answered`.

## next_prompt

The first message after the last one the bridge took, a stopped one or an
answered one. Handing it out writes nothing: the bridge says it `took` it on its
next sync, and until then the same message is offered again.

## take_chat_sync

A chat's sync is a run's, plus the message path: the bridge says which message
it last took and whether its agent is ready, and the reply carries the next
message (`prompt`) and the last one the person stopped (`halt`).

## take_chat_result

The end of a chat's sandbox: idle, cancelled, or failed with its error.
