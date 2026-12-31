"""A board row's second line below lg: its date, checklist, reason, category, priority
and number, and the AI chip."""

def:pub TaskMetaLine(
    task: TaskRow,
    today: str,
    alert: str,
    merged: bool,
    onMarkDone: Callable[[str], any],
) -> JsxElement;
