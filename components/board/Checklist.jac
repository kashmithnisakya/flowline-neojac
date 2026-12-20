"""The task sheet's checklist: a count, one row an item and an add row, each write sent at once through its walker."""

import from "sonner" { toast }

def:pub ChecklistEditor(
    taskId: str, items: list[dict[str, any]], onChange: Callable[[TaskView], any] = None
) -> JsxElement;
