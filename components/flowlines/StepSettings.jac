"""The step inspector's settings: name, owner, what happens there, kind and colour, each saved on its own."""

def:pub StepSettings(
    form: dict[str, str],
    roleOptions: list[str] = [],
    onField: Callable[[str, str], any] = None,
    onNameCommit: Callable[[], any] = None,
) -> JsxElement;
