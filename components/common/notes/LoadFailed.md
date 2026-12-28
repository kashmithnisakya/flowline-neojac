# LoadFailed

What a page shows when its data did not arrive. Two volumes: a full panel
for a first load that produced nothing (an empty board must not read as "no
tasks"), and a one-line strip when a later refresh failed but the page still
has data worth keeping on screen.

Both take the failure's `kind` (`failureOf` in `lib/failure`) and say what
happened instead of one sentence for everything:

| Kind | The panel says | Offers |
|---|---|---|
| `offline` | You are offline. This page will refresh when you are back. | nothing to press: it retries on reconnect |
| `unreachable` | Flowline did not respond. Check your connection, or try again in a moment. | Try again |
| `server` | Flowline could not answer just now. Nothing was lost. | Try again |
| `page`, `refused` | This page hit a problem showing your data. Your work is safe. | Try again, and another page |

`detail` replaces the sentence for a panel that is not a failed call (an
agent that is gone). With no `onRetry` the way out is the panel's only
action.

## PlainFailed

The panel with `plain` on, for setup (#270): the page's own card with a title and
one full-width button, since a red panel is a hard first screen for someone who
is only signing up. It says and retries the same things. It offers no other
page, as there is none to go to yet.

## leaveIfSignedOut

A refused call may be a session that ended while the tab stayed open. Ask
the account service again (the cached answer is dropped first), and send a
signed-out visitor to `/login`, where the "session expired" note is waiting.

## recovering

What a failure does by itself, as an effect's cleanup. Offline: retry on the
browser's `online` event, and at once when the connection came back between
the failure and this effect, or that event is missed and nothing is left to
press. Refused: the session check. It always returns a function, since an
effect's cleanup must be callable.

## useRecovery

Runs `recovering` once per kind, not per render: a page's `onRetry` is a new
function each time it is shown, and listing it would retry in a loop.
Answers whether the panel is in its offline state.

## FailureActions

The way out is a plain link, a full page load, on purpose: a page that
cannot read a reply is often an old bundle after a deploy, and a routed
link would keep running it. `outHref=""` is for a section of a page (the
Overview's charts), where the rest of the page is the way forward.

## StaleDataStrip

`title` is for a strip inside a page, where what failed needs a name.
`since` is the wall-clock time of the last good load ("10:42"); empty
hides the "showing data from" part. Offline, the Retry link gives way to
"Refreshes when you are back".
