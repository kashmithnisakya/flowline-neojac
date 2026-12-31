# workspace

The workspace read every page fires together with its own data, cached
for a minute in module state. The runtime's own reader cache is flushed by
any walker it cannot classify (every task list, by design), and a page fires
one in the same batch, so this cell is what actually serves a second mount;
BoardSnapshot primes it from the board's own result and every roster writer
calls forgetWorkspace() after its write. A task write that can change a
project's open count calls recountProjects() instead.

## emptyWorkspace

The last view, when it landed (ms) and the read in flight, so two mounts
in the same tick make one request. A dict cell, not a `has`: every page
reads the same one, and a full page load starts it empty.
The shape a failed read comes back as: every list empty, nothing connected.
`why` is the failure's kind (`failureOf` in `lib/failure`), for the page that
shows a failure panel; a read that worked carries `""`.

## shapeOf

A WorkspaceView (or a BoardData, which carries the same fields) as the
dict pages consume.

## rememberWorkspace

Keep this view as the workspace for the next minute. The board calls it
with its snapshot, so the pages after it mount without a request. The
sidebar hears `flowline:workspace` and redraws its projects from the cache.

## cachedProjects

The cached view's projects, whatever its age: the sidebar lists them and
never reads the workspace itself. Empty before any page has read it.

## cachedView

The whole cached view, whatever its age, or None before any page has read it.
Getting started draws from it (`lib/guide`).

## rememberGuide

Put a guide `NoteGuide` answered into the cached view and tell the parts that draw it,
with no second read: the flow line page notes its first visit this way, and the gate
counts every `GetWorkspace` those pages make. It stores a new view, not the old one
changed: a part that keeps the view in its state redraws only for a new object.

## workspaceKnown

False until a page has read the workspace once, so an empty `cachedProjects`
can be told from a workspace with no project.

## cachedAiOpen

How many AI runs were open when the workspace was last read, for the sidebar.

## chatNeedsKey

Whether a new chat has to ask for an Anthropic key. False until a page has read the
workspace, so the panel never asks for one that may be there.

## forgetWorkspace

Drop the cached view: every roster writer calls this right after its
write, before any refetch, and a session change does too.

## loadWorkspace

The workspace view: the cached one while it is younger than TTL_MS,
otherwise one GetWorkspace shared by every caller until it lands. A
failed read is the empty shape and leaves nothing cached.

## recountProjects

Read the projects' counts again, without waiting: a move into or out of
Done, a new task, a delete or a save from the sheet changes a project's
tallies, and the sidebar and the Workspace page's table show them from this
cache. A plain function, so a caller cannot drop its coroutine.

## fetchCounts

ListProjects (the roster's projects, tallies included) put into the cached
view, then `flowline:workspace` so the sidebar redraws. Only the newest
ask is kept, and a view that was forgotten is read whole instead: a roster
write dropped it and nothing else on the page reads it again.
