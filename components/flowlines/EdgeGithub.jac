"""The arrow editor's GitHub part: the arrow's label, whether it stays on, and in words what the label does."""

def:pub EdgeGithub(
    form: dict[str, str],
    onField: Callable[[str, str], any] = None,
    onSave: Callable[[], any] = None,
) -> JsxElement;
