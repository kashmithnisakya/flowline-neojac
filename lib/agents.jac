"""Agents in the browser: an agent as a draft to save, how a row names its steps and model, and the starting canvas."""

def:pub draftOf(a: AgentView) -> dict[str, any];

def:pub offeredTools(held: list[str], sandbox: bool) -> list[dict[str, str]];

def:pub toolKind(key: str) -> str;
def:pub covers(access: dict[str, bool], kind: str) -> bool;

def:pub eventWord(key: str) -> str;

def:pub stepName(steps: list[StepView], sid: str) -> str;
def:pub whenText(event: str, stepIds: list[str], steps: list[StepView]) -> str;

def:pub modelReady(model: str, models: list[list[str]]) -> bool;

def:pub modelLabel(model: str, models: list[list[str]]) -> str;
def:pub statusOf(a: AgentView, models: list[list[str]], sandbox: bool) -> list[str];

def:pub modelShort(model: str) -> str;
def:pub stepsText(stepIds: list[str], steps: list[StepView]) -> str;

def:pub nodeId -> str;
def:pub startCanvas(a: AgentView) -> dict[str, any];
