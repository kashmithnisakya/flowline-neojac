"""The interactive frame of a board row: it opens the task, opens the move menu and takes a dragged task beside it."""

glob:pub DRAG_TYPE: str = "text/x-flowline-task";

def:pub RowShell(
    taskId: str,
    className: str,
    onOpen: Callable[[], any],
    onMoveKey: Callable[[], any],
    onDropBeside: Callable[[str, str, bool], any],
    children: any = None,
) -> JsxElement;
