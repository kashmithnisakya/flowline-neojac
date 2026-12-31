# CommandPalette

⌘K palette: jump to a page, run an action, reopen a recent task or find one
by title. Pages match on keywords as well as labels; tasks are searched on the
server (ListTasks with `q`) once the query has two characters. NAV_PAGES and
PageIcon are also the sidebar's and the tab bar's, so every list agrees.

## WORKSPACE_TABS

`active` for the chat row, which moves down as task results land.

## matches

Every whitespace-separated term of the query appears in the label or keywords.

## readRecent

Recently opened tasks as [{id, title, project}], newest first.

## PageIcon

The 16px outline icon for a page, action or row. Unknown names draw a task.

## CommandPalette

The query the loaded rows answer; the list shows "Searching…"
while it lags the box. A ref carries the latest query into the
timer so a slow answer to an old query cannot overwrite a newer one.

A query whose Enter came before its task search answered.

Reset the query each time the palette opens and reread the recent tasks.

Search the server a beat after typing stops. ListTasks is not a cached
reader (a task list must not go stale), so every distinct query is a
round trip; the debounce is what keeps the count down.

Always return a cleanup FUNCTION: React only skips a destroy
that is `undefined`, so an effect that returns None (which is
`null` in the emitted JS) gets called and throws.

The board's placement rule: the task's own step, else the first step of
the kind its legacy status maps to, else the status itself.

A typed query becomes the last row instead, so Enter on a title
still opens the task.

One flat list for the cursor: pages, actions, recent tasks, tasks, the chat.

Until the user moves, the cursor rests on the first row that is not the
page they are already on, and never on the chat row: an Enter typed before
the task search answers must not start a chat.

Already there: the page cannot remount, so tell it directly.

An Enter that beat the task search runs once the rows it was for land.

"Keyboard shortcuts" opens the list of keys (#95) by a `flowline:keys` window
event, as New task and the chat are asked for. It is left out where the only
pointer is a finger (`touchOnly`): a phone has no keys to list.

The ⌘/ hint: open the chat with what is typed in its composer, not sent.
Stopped here so the layout's own ⌘/ does not toggle the chat behind the palette.

A row whose label is exactly what was typed starts selected, ahead of the pages and
sections listed above it: "sign out" and Enter signs out, where Settings › Account
(which holds the button) came first (#291 item 5). The page already open is still
passed over.
