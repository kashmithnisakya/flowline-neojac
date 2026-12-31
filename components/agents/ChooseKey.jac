"""The key part of choosing a coding agent: a field for its maker's key, or the key
already saved and Change key."""

def:pub ChooseKey(
    maker: str,
    asks: bool,
    apiKey: str,
    onType: Callable[[str], any],
    onKey: Callable[[], any],
) -> JsxElement;
