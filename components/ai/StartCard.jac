"""The first visit's card: the key field, or the key already saved, what it means, and Start agents."""

def:pub StartCard(
    words: AgentsWords,
    provider: str,
    maker: str,
    keyLast: str,
    busy: bool,
    refused: str,
    onStart: Callable[[str], any],
    onKey: Callable[[], any],
) -> JsxElement;
