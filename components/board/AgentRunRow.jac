"""One AI run in the task sheet as a card: dashed while open, solid once settled, with Retry or Cancel."""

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
