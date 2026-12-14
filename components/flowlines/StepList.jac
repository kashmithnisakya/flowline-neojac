"""The flow line as an ordered list, the phone's default view."""

def:pub StepList(
    steps: list[StepView],
    colOf: dict[str, int],
    selectedId: str = "",
    onOpen: Callable[[str], any] = None,
) -> JsxElement;
