# acp

Written by hand, as lines of JSON: the protocol's Python library would embed
CPython in this program. The message shapes are those the Claude Agent SDK's
adapter sent in phase 0 (issue #124), and those of Codex's (#222).
`tests/smoke/fake_agent.py` plays both.

## LINE_BYTES

One message is one line, and a tool's output can be long.

## SIGN_IN_NEEDED

A missing or wrong key fails Claude's prompt with this, not the session. Codex answers it
to `session/new` when nobody signed in.

## KEY_REFUSED

A key OpenAI refuses fails Codex's prompt with these words in the message, and no code of
its own: signing in checks nothing.

## AgentFailed

Its message is for a person, and is the run's error.

## Agent.log

The end of what the agent printed to its error stream. It goes to the bridge's own
log when a run fails, and never to Flowline.

## Agent.call

One request, and its answer. An agent that stops answers every open call with a
failure.

## Agent.answer

A permission request is answered from a task of its own (`Agent.reply`), so the
listener keeps reading while a person decides. `on_ask` is async for that.

## Agent.reply

An ask that raises is answered `cancelled`, so the agent never waits on it for ever.

## Agent.open

`fs` and `terminal` are refused: the agent works on its own checkout with its own
tools. A mode the agent does not know ends the run before the prompt is sent.

`sign_in` is for an agent that takes its key over the protocol (Codex): so the key is in no
variable a command it runs could read.
