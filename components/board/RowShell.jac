"""The interactive frame of a board row: it opens the task and its move menu, takes a dragged task, and swipes on a phone."""

glob:pub DRAG_TYPE: str = "text/x-flowline-task";

def:pub RowShell(
    taskId: str,
    className: str,
    onOpen: Callable[[], any],
    onMoveKey: Callable[[], any],
    onDropBeside: Callable[[str, str, bool], any],
    children: any = None,
    onDone: Callable[[], any] | None = None,
) -> JsxElement;
