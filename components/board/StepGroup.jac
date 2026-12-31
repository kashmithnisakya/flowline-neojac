"""One flow line step on the board: its header, then its tasks as rows while open; an
empty step is its header alone."""

def:pub StepGroup(
    columnKey: str,
    label: str,
    kind: str,
    color: str,
    tasks: list[TaskRow],
    open: bool,
    overdue: int,
    today: str,
    selectedId: str,
    doneKey: str,
    route: dict[str, any],
    onToggle: Callable[[], any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropTask: Callable[[str, str], any],
    onDropBeside: Callable[[str, str, bool], any],
    onAdd: Callable[[str], any] | None = None,
    empty: str = "No tasks yet",
    fold: str = "",
    footer: any = None,
    owner: str = "",
) -> JsxElement;
