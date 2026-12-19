"""One task on the board as a row: the title block, its data cells or meta line, and the move button."""

def:pub TaskLine(
    task: TaskRow,
    today: str,
    color: str,
    kind: str,
    selected: bool,
    columnKey: str,
    doneKey: str,
    role: str,
    route: dict[str, any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropBeside: Callable[[str, str, bool], any],
) -> JsxElement;
