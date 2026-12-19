"""The chat's conversation: where it starts from, each turn, and the wait while the agent starts or answers."""

def:pub ChatLog(
    turns: list[ChatTurn],
    state: str,
    project: str,
    repo: str,
    roomy: bool,
    onStop: Callable[[], any],
) -> JsxElement;
