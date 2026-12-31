"""What a person can do with an AI run in the task sheet: read it on GitHub, retry it or
cancel it."""

def:pub RunActions(
    run: AgentRunView,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement;
