"""The chat's conversation: what to ask first, where it starts, each turn, and the wait while the agent works."""

glob SUGGESTIONS: list[str] = [
    "What is late, and why?",
    "What waits on review?",
    "Write today's standup",
];

def:pub ChatLog(
    turns: list[ChatTurn],
    state: str,
    project: str,
    repo: str,
    roomy: bool,
    onStop: Callable[[], any],
    onSuggest: Callable[[str], any] = None,
    needsKey: bool = False,
    onKey: Callable[[], any] = None,
) -> JsxElement;
