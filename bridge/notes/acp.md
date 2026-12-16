# acp

Written by hand, as lines of JSON: the protocol's Python library would embed
CPython in this program. The message shapes are those the Claude Agent SDK's
adapter sent in phase 0 (issue #124), and `tests/smoke/fake_agent.py` plays them.

## LINE_BYTES

One message is one line, and a tool's output can be long.

## SIGN_IN_NEEDED

A missing or wrong key fails the prompt with this, not the session.

## AgentFailed

Its message is for a person, and is the run's error.

## Agent.log

The end of what the agent printed to its error stream. It goes to the bridge's own
log when a run fails, and never to Flowline.

## Agent.call

One request, and its answer. An agent that stops answers every open call with a
failure.

## Agent.open

`fs` and `terminal` are refused: the agent works on its own checkout with its own
tools. A mode the agent does not know ends the run before the prompt is sent.
