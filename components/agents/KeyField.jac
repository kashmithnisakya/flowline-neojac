"""The API key field and its save button: the key is held while typed and never shown again."""

def:pub KeyField(
    provider: str, secretsReady: bool, busy: bool, onSave: Callable[[str], any]
) -> JsxElement;
