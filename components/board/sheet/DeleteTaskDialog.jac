"""The question asked once before a task is deleted from its sheet, saying what goes with it."""

def:pub DeleteTaskDialog(
    open: bool,
    title: str,
    hasIssue: bool,
    busy: bool,
    onConfirm: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement;
