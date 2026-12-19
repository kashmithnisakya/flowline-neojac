"""Agents in the browser: an agent as a draft, how a row names its steps and model, and a save that keeps others' edits."""

import from stdjac { decode }

glob AGENT_EDITS: list[str] = ["prompt", "rules", "model", "commands", "repo_id"];

def:pub draftOf(a: AgentView) -> dict[str, any];

def:pub toolKind(key: str) -> str;

def:pub eventWord(key: str) -> str;

def:pub stepName(steps: list[StepView], sid: str) -> str;
def:pub whenText(event: str, stepIds: list[str], steps: list[StepView]) -> str;

def:pub modelReady(model: str, models: list[list[str]]) -> bool;

def:pub statusOf(a: AgentView, models: list[list[str]], sandbox: bool) -> list[str];

def:pub modelShort(model: str) -> str;
def:pub stepsText(stepIds: list[str], steps: list[StepView]) -> str;
def:pub modelOptions -> list[list[str]];
def:pub editsOver(fresh: AgentView, base: dict[str, any], draft: dict[str, any]) -> dict[str, any];
async def:pub saveAgentEdits(
    id: str, base: dict[str, any], draft: dict[str, any]
) -> dict[str, any];
