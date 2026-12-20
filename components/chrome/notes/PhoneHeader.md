# PhoneHeader

The phone header below lg, 48 px (`--phone-bar`). On a project page (`SCOPED`)
it holds the project and its picker, elsewhere the mark and the page's name;
then search, New task on the board, and the workspace menu (`WorkspaceMenu`). The chat sits in the tab
bar.

The palette's search is the header's. The board's own title filter is behind
the icon beside its tabs (`BoardActions`).

## askNewTask

The same event the palette and the N key use, so a board that is still loading
opens the dialog once it can, and an unsaved task sheet asks first.
