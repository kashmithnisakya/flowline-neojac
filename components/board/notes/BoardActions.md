# BoardActions

The board's header actions: Sync GitHub while connected, and New task.

Below lg New task is the phone header's plus. Below md the search field and the
filters wait behind one icon, so the first task is not pushed down by controls
nobody has asked for; the icon says how many filters are on, since the row that
would show them is closed. A board that failed to load has no such row, so it
has no icon either (`onFilters` is None). Sync GitHub is an icon there too.
