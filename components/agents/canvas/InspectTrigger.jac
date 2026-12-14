"""The settings of a canvas's When node, which are the agent's own setup."""

def:pub InspectTrigger(
    steps: list[StepView],
    picked: list[str],
    event: str,
    onToggleStep: Callable[[str], any],
    onEvent: Callable[[str], any],
) -> JsxElement;
