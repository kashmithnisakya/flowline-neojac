"""One dropdown for the agent forms: the registry Select over rows of value and label, a blank value included."""

glob BLANK: str = "__blank";

def:pub PickMenu(
    id: str,
    value: str,
    options: list[list[str]],
    onPick: Callable[[str], any],
    placeholder: str = "",
) -> JsxElement;
