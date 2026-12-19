"""The hand-off dialog a move opens: a review date and a pull request link for a review, a note for a block."""

def:pub MoveDialog(
    open: bool,
    status: str,
    kind: str = "handoff",
    taskTitle: str,
    form: dict[str, str],
    saving: bool,
    onField: Callable[[str, str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    taskId: str = "",
) -> JsxElement;
