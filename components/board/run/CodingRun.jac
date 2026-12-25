"""One coding run in the task sheet as a card: its head opens what the agent did, step by step."""

import from "react" { useEffect }

def:pub CodingRun(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
    onAnswered: Callable[[], any] = None,
) -> JsxElement;
