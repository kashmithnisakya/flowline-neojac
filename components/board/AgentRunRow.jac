"""One AI run in the task sheet as a card: a coding run's own card, or an old review drawn here as history."""

def plural(n: int, word: str) -> str;
def:pub runStatus(run: AgentRunView) -> str;
def:pub runLine(run: AgentRunView) -> str;

def:pub AgentRunRow(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
    onAnswered: Callable[[], any] = None,
) -> JsxElement;
