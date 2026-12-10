def:pub NewStepForm(
    name: str,
    problem: str = "",
    saving: bool = False,
    onName: Callable[[str], any] = None,
    onCommit: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
) -> JsxElement;
