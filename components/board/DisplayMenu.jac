"""The board's Display menu: the Done window, empty groups, folding every group and the column widths."""

glob:pub HIDE_EMPTY_KEY: str = "flowline-board-hide-empty";

def:pub loadHideEmpty -> bool;
def:pub keepHideEmpty(on: bool);

def:pub DisplayMenu(
    hideDone: bool,
    hideEmpty: bool,
    doneLabel: str,
    onHideDone: Callable[[], any],
    onHideEmpty: Callable[[], any],
    onExpandAll: Callable[[], any],
    onCollapseAll: Callable[[], any],
) -> JsxElement;
