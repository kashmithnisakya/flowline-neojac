"""One station on the flow line: its mark, its name and one line of owner and count, a
button that opens the step."""

def:pub Station(
    step: StepView,
    rect: list[float],
    selected: bool = False,
    onSelect: Callable[[str], any] = None,
) -> JsxElement;
