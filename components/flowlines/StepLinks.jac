"""A step's arrows in the inspector: where it goes to and comes from, with a remove button on each."""

def TransitionRow(label: str, back: bool, onRemove: Callable[[], any] = None) -> JsxElement;

def:pub StepLinks(
    step: StepView, steps: list[StepView], onUnlink: Callable[[str, str], any] = None
) -> JsxElement;
