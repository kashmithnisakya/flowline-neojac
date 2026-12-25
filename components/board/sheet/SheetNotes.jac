"""The task sheet's notes: Markdown until focused, then a borderless field that grows; a skeleton until they load."""

def:pub SheetNotes(
    notes: str,
    hasNotes: bool,
    editing: bool,
    shown: bool,
    failed: bool,
    onEdit: Callable[[bool], any],
    onChange: Callable[[str], any],
    onRetry: Callable[[], any],
) -> JsxElement;
