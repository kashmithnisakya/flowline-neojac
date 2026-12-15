"""A step's add button on the board: a plus that opens a new task in that step."""

def:pub StepAdd(label: str, onAdd: Callable[[], any], shown: bool = False) -> JsxElement;
