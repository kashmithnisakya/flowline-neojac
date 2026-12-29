"""One AI run as a line: the task and where it ran, what the run came to, when, and the
action that applies."""

import from "@jac/runtime" { Link }

def:pub RunLine(
    run: AgentRunLine,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement;
