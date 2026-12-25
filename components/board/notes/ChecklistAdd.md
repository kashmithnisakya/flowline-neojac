# ChecklistAdd

The checklist's last row (R14 of the polish audit): a quiet "+ Add item" in
the list, not a bordered field under it. Pressed, it becomes an empty box and
a line to type in. Enter adds the item and leaves the line open and empty for
the next one; Escape, or leaving it empty, puts "+ Add item" back. Text left
in the line when it loses focus stays there. The sheet keeps itself open for
that Escape (`data-checklist-new`).

## ChecklistAdd

`busy` is the checklist's own write in flight: Enter waits for it rather than
clearing a line it could not add. At 50 items the row says the list is full.
