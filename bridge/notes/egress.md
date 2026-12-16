# egress

The sandbox's network has no other way out, so what this refuses the agent cannot
reach. It reads where a connection goes and never what it carries: https passes
through as it is.

## DROPPED

Headers that are between the caller and the proxy, so they go no further.

## Refused

Carries the status line the caller gets.

## split_address

Raises `ValueError` on anything but a host and a port.

## wanted

What a request line asks for. A `CONNECT` is https. A plain `http://` request is
for a Flowline on a developer's machine, and `line` is then the request line its
server expects.

## one_request

One request a connection: a second one on the same connection would go to the
first one's address without being read.

## Egress

`flowline` alone may have a private address, since a self-hosted server often
has one. Any other name that answers with a private address is refused, so a name
cannot be pointed at the machine's own network.

## Egress.look_up

Apart from `connect` so that a test can answer for a name.

## Egress.connect

Connects to the address it checked, never to the name again: the name could
answer differently the second time.

## keep_door

Reads every address before it listens, so a wrong one ends the program at once.
