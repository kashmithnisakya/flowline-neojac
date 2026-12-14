"""The responsibility editor's fields: where it runs, how far it may go, instructions, the model and its switch."""

def:pub ResponsibilityFields(
    form: dict[str, str],
    picked: list[str],
    steps: list[StepView],
    onField: Callable[[str, str], any],
    onToggleStep: Callable[[str], any],
) -> JsxElement;
