"""The task sheet's top bar: the route through this step, Move, a menu of rarer actions, and Close."""

glob ICON_BUTTON: str = "inline-flex size-7 max-lg:size-11 items-center justify-center rounded-md "
    "text-muted-foreground hover:bg-accent hover:text-foreground";

def Arrow -> JsxElement;

def:pub SheetHead(
    prevLabel: str,
    hereLabel: str,
    hereColor: str,
    nextLabel: str,
    moveOpen: bool,
    onMoveOpen: Callable[[bool], any],
    hereKey: str,
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    steps: list[any],
    onPick: Callable[[str], any],
    deleting: bool,
    saving: bool,
    onDelete: Callable[[], any],
    onMenuClosed: Callable[[any], any],
    onClose: Callable[[], any],
    onProject: Callable[[], any] = None,
) -> JsxElement;
