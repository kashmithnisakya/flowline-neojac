"""The form that names a new step in the edit column: a step exists only once it has a name of its own."""

def:pub NewStepForm(
    name: str,
    problem: str = "",
    saving: bool = False,
    onName: Callable[[str], any] = None,
    onCommit: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
) -> JsxElement;
