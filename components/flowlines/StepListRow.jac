"""One step in the phone's step list: its badge and count, owner and blurb, and where work can go from it."""

def:pub StepListRow(
    step: StepView,
    outs: list[dict[str, str]],
    selected: bool = False,
    onOpen: Callable[[str], any] = None,
) -> JsxElement;
