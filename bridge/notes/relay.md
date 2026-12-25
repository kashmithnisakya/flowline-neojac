# relay

An event is stored once by its number, so numbers carry on from the job's `seq`
and one that was sent is never changed: what comes later is a new event. One that
was not sent yet is rewritten in place.

## EVENTS_MOST

The most events a run sends when its job names no `limits.events` (`Relay.most`). After
it a notice says that the rest is left out. Notices count too.

## Relay.steps

The tool calls the agent made, each counted the first time its id is heard, however
often it moves after. Sent in `usage` as `steps`, which Flowline keeps and the step
limit reads.

## Relay.add

A step carries only what changed. Flowline keeps the rest of its row.

## Relay.hear

The agent's thoughts, its commands and its settings are not passed on. Neither is
what a tool read or printed, which is the repository's content.

## Relay.hear_words

The message said last is the run's summary.

## Relay.hear_plan

A plan's `body` is JSON: a list of `{"text", "status"}`.

## Relay.pass_words

A message goes out when it ends, or in parts cut at a space when it is long or has
been going on for a while. The parts share a `ref`.

## Relay.ask_of

What a person reads before answering, through `hide` like every text that leaves. The
title and body are cut, and the server cuts again.

## ask_body

The protocol's `diff` items as old lines then new ones (`-` and `+`), paths inside the
checkout made relative, or else the command. Not a minimal diff: `difflib` and `typing`
would embed CPython in this program, and Claude's edits name the replaced text anyway.
