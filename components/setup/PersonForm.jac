"""The setup form that adds one person, or fixes one picked from the list: names and an optional role."""

def:pub PersonForm(
    first: str,
    last: str,
    role: str,
    firstError: str,
    busy: bool,
    editing: bool,
    onField: Callable[[str, str], any],
    onSubmit: Callable[[any], any],
    onCancel: Callable[[], any],
) -> JsxElement;
