"""One AI run in the task sheet as a card: a review drawn here, dashed while open, or a coding run's own card."""

def plural(n: int, word: str) -> str;
def:pub runStatus(run: AgentRunView) -> str;
def:pub runLine(run: AgentRunView) -> str;

def:pub AgentRunRow(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement;
