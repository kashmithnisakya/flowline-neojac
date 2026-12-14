"""The task sheet's checklist: add, check, rename and remove, each written at once through its own walker."""

import from "sonner" { toast }

def:pub ChecklistEditor(
    taskId: str, items: list[dict[str, any]], onChange: Callable[[TaskView], any] = None
) -> JsxElement;
