"""One checklist item: its box, its text (struck through once done, renamed in place) and a remove that waits."""

def:pub ChecklistRow(
    item: dict[str, any],
    busy: bool,
    onSet: Callable[[str, str, str], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
