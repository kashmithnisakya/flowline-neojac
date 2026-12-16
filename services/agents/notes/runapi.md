# runapi

How a coding run's bridge reaches Flowline: it calls out, and nothing calls in.
The caller holds no account, so `root` raises here: the workspace comes from
the run's token. Neither route waits on GitHub, a model or a sandbox, since a
route runs on the thread that accepts requests.

## RUN_CALLS_PER_MINUTE

For each token. The bridge syncs every 2 seconds, which is 30 a minute.

## turned_away

A refusal, as {"ok": false, "error"}. It names no reason beyond the code.

## keep_usage

The cost in USD and the tokens, as this attempt last reported them. A usage
with no cost yet keeps the last one. The context in use and its size are not
kept: nothing reads them.

## renew_lease

Push the run's lease out, once less than half of it is left, so a sync with
nothing new writes nothing. A cancelled run's lease is left to run out, so a bridge
that does not stop is stopped.

## with_run

What both routes check, in order: the size (413), the bridge's token (401), its
call limit (429), the body (400), then that the run is this workspace's, open,
and on the `attempt` that is asking (409). An exception is let out on purpose:
the runtime keeps nothing of a call that raises, and the bridge sends it again.

## take_sync

Store the events and the usage, renew the lease, and say how far the run has
been stored, whether a person cancelled it, and their answer to its question.
There is no `answer` yet: nothing takes a question.

## take_result

Hold what the run came to until a tick settles it. The first result of an
attempt stands, so a result sent twice changes nothing.
