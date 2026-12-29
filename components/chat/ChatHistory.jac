"""The chat's history: the workspace's last chats, newest first, to open one again."""

def:pub ChatHistory(
    chats: list[ChatLine],
    loaded: bool,
    current: str,
    onPick: Callable[[str], any],
    agent: str = "",
) -> JsxElement;
