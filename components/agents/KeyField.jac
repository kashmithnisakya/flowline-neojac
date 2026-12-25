"""The API key field and the button that sends it: the key is held while typed and never shown again."""

def:pub KeyField(
    provider: str,
    label: str,
    act: str,
    secretsReady: bool,
    busy: bool,
    onSave: Callable[[str], any],
) -> JsxElement;
