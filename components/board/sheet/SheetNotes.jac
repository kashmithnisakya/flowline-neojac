"""The task sheet's notes: rendered once written, a textarea while editing, a skeleton until they load."""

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
