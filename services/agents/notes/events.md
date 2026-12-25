# events

A coding run's events. The run API writes them as the bridge reports, and the
run panel reads them here.

## EVENT_TEXT

The most characters kept of each text an event carries; a longer one is cut. A
body is cut at RUN_LIMITS' `diff_bytes`.

## sent_text

A text the bridge sent, cut to `most`, or `held` when it sent none.

## good_events

Whether a sync's events can be stored: a list, each with a kind and a whole
number `seq` from 1 up. A kind nobody knows is fine, so a later bridge can send
more without a change here.

## store_events

Store what the run does not hold yet. An event numbered at or under the run's
`seq` was stored before, so a sync sent twice adds nothing. A plan and a step
with a `ref` rewrite their own row of this attempt: the row takes the new
number, keeps its `first_seq` and `at`, and keeps any text the event left out.

An attempt keeps at most `most` rows (`EVENTS_CAP`, the job's `limits.events`), counted
off the rows this sync loads anyway for the rewrites, so no counter is kept. Past it a
new row is not made, but its number is taken, so the bridge drops it; a rewrite of a
held row still lands, and `NOTICES_PAST` more notices do, so the bridge's "Too many
steps" and a limit's stop are told. A chat's attempt is one sandbox, so a chat keeps
`most` rows a sandbox; its `turn` events move `answered` off the sync, stored or not.

## ListRunEvents.after

The run's events numbered after this one, in order. 0 starts at the beginning,
and the next page starts after the `last_seq` this one reports. The lookup
base refuses a run of another workspace.
