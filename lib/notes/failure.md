# failure

Which kind of failure a page's load met, so the panel says what happened and
offers a way forward that is not the action that just failed. A page's
`except` keeps `failureOf(e)` beside its failed flag and hands it to
`LoadFailed` or `StaleDataStrip`.

## FAILURE_TEXT

The sentence for each kind. None of them blames the connection unless no
answer came, and `refused` reads like `page` because the visitor sees the
same thing: the session check that tells them apart is the panel's.

## failureOf

The runtime raises one class per way a call fails:

| Raised | Kind |
|---|---|
| `RemoteUnavailable`, the browser offline | `offline` |
| `RemoteUnavailable`, the browser online | `unreachable` |
| `RemoteFailed`, `RemoteTimeout` | `server` |
| `RemoteDecodeError` on a reply that is not JSON (a proxy's error page) | `server` |
| `RemoteRejected` (no session, or arguments the server would not take) | `refused` |
| anything else: a reply of the wrong shape, a `TypeError` in the page | `page` |

The "not JSON" test reads the runtime's `detail`. If a release rewords it, a
proxy's error page reads as `page`, which is still not a wrong sentence.

## failureText

A kind nobody named reads as `server`.

## offersWayOut

Whether another page is worth offering: yes when this page is the problem,
no when the server or the connection is, since the other page would fail too.
