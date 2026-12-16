# sync

Both routes are in `services/agents/runapi`. A call waits on the network, so it
runs on a thread of its own.

## Stay

A redirect is an answer like any other. Following one would carry the token to
another address.

## Line.gone

Set on 400, 401 and 409: nothing the bridge could send would be taken, so it stops
the agent and ends.

## Line.slow_down

Anything else is tried again, with longer waits. A body that is too large is sent
again with half the events.

## Line.finish

The events that are left, then the result.
