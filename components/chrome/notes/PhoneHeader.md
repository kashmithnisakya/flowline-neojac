# PhoneHeader

The phone header below lg, 48 px (`--phone-bar`). On a project page (`SCOPED`)
it holds the project and its picker, elsewhere the mark and the page's name;
then search, New task on the board, and the workspace menu (`WorkspaceMenu`). The chat sits in the tab
bar.

Elsewhere the page's own h1 is the large title (34 px below lg, styles/
global.css), and the bar's name shows only once that h1 has scrolled under the
bar, as an iOS large title folds into its bar (R6 of the polish audit), so a
phone never shows the page's name twice. A page with no h1 in view keeps the
name in the bar.

The palette's search is the header's. The board's own title filter is behind
the icon beside its tabs (`BoardActions`).

## askNewTask

The same event the palette and the N key use, so a board that is still loading
opens the dialog once it can, and an unsaved task sheet asks first.

## titleGone

Whether the page's first visible h1 in `main` is under the bar or missing.
Read on scroll and whenever `main` changes size, since a page draws its h1
once its data lands.
