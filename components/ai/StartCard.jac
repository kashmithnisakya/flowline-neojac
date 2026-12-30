"""The first visit's card: the coding agent, its key or the one already saved, what that
means, and Start agents."""

def:pub StartCard(
    runner: str,
    keys: AiKeys,
    busy: bool,
    refused: str,
    onStart: Callable[[str, str], any],
    onKey: Callable[[str], any],
) -> JsxElement;
