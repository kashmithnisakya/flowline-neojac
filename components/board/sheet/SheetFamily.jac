"""The open task's GitHub sub-issues as rows that open them, or the link up to its parent issue."""

def stepLabel(kid: TaskRow, keys: list[str], labels: list[str]) -> str;

def:pub SheetFamily(
    family: list[TaskRow],
    total: int,
    done: int,
    keys: list[str],
    labels: list[str],
    onOpen: Callable[[str], any],
) -> JsxElement;
