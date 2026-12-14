"""One task on a step's sheet: title, priority, assignees and due date, as a button that opens the task sheet."""

glob DUE_TINT: dict[str, str] = {
    "overdue": "text-danger",
    "soon": "text-warning",
    "": "text-text-tertiary",
};

def:pub StepTaskRow(task: TaskRow, today: str, onOpen: Callable[[str], any] = None) -> JsxElement;
