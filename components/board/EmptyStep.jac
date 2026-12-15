"""An empty step on the board, folded to one line: the step's icon and name, why it shows nothing, and the add button."""

def:pub foldNote(done: bool, hidden: bool, filtered: bool, droppable: bool) -> str;

def:pub EmptyStep(
    label: str, color: str, kind: str, note: str, onAdd: Callable[[], any] | None = None
) -> JsxElement;
