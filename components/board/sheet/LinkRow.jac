"""A task sheet property row holding a GitHub link: a paste field, the state it reports and a way to open it."""

def OpenLink(url: str) -> JsxElement;

def:pub LinkRow(
    label: str,
    aria: str,
    placeholder: str,
    value: str,
    onChange: Callable[[str], any],
    state: str = "",
    error: str = "",
) -> JsxElement;
