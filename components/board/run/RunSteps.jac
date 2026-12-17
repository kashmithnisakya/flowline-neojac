"""A coding run's steps and messages in the order they came, the newest dozen until the rest is asked for."""

glob LATEST: int = 12;

def emptyText(run: AgentRunView) -> str;

def:pub RunSteps(run: AgentRunView, rows: list[RunEventView]) -> JsxElement;
