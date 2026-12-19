# ResponsibilityEditor

The dialog that edits one AI responsibility on a role. `EditResponsibility` owns
the form; this renders it and reports each change through `onField` /
`onToggleStep`. Remove sits apart from Save, on the left. It is opened from state,
so what opened it takes focus back through `onClosed`.
