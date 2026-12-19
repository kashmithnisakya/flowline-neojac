# AddRow

A group's last row on the Workspace page: one button, as wide as the group,
that adds a row to it (#81). It is 44 px tall at every width. The group clips
its children, so the focus outline is drawn inside the row. `pad` is the
group's own row padding, written whole (`px-3`, `px-4`) so Tailwind sees it.

## AddRow

`focus` takes the keyboard's focus when the row is drawn: the Roles section
swaps this row for its inline form, so the row comes back where the focus was
when the form closes. A section that opens a dialog leaves it off, since a
dialog hands the focus back by itself.

`onAdd` may be async, so it is handed on as a value and never called as a
statement.
