# model

The model's key stays with the bridge (S11 in the sandbox review). The agent is given a
stand-in key and the door's address (`ANTHROPIC_BASE_URL` for Claude), so the model sees a
key that works only through this door, for as long as its sandbox lives. The door takes
one request a connection, puts the real key on it and sends it on through the proxy.

## STAND_IN

How a stand-in starts, so a test can tell it from a key. It is a run secret like the key
(`secrets_of`): it is hidden in what leaves, and a change holding it is not pushed.

## NOT_SENT

Headers that go no further: those between the agent and the door, and any key the agent
sends, so no key but the workspace's reaches the model.

## Door

`to` is where the model is (`https://api.anthropic.com/v1`), and the door takes only paths
under its path. `proxy` and `proxy_key` are the sandbox's proxy and the key only the bridge
holds, which the proxy asks for before it lets anyone reach the model (`way_out`).

## Door.reach

Through the proxy with a `CONNECT` and the proxy's key, then TLS to the model with the
system's certificates. With no proxy (the fake host) it connects to `to` itself.

## Door.serve

`401` for any key but the stand-in, `403` for a path outside `to`'s. What comes back is
passed to the agent as it arrives, so a streamed answer streams.
