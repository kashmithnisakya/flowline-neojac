"""The segmented switch the flow line's toolbar is built from."""

def:pub Segmented(
    label: str,
    options: list[dict[str, str]],
    value: str,
    onChange: Callable[[str], any] = None,
    className: str = "",
) -> JsxElement;
