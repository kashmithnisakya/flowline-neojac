"""A step's place on the board as a drop target: a task dropped anywhere on it moves to that step."""

def:pub StepDrop(
    columnKey: str,
    label: str,
    folded: bool,
    onDropTask: Callable[[str, str], any],
    children: any = None,
) -> JsxElement;
