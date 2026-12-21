"""Agents in the browser: how a page names an agent's steps and model, its skill file as a file, and the one save."""

import from stdjac { decode }

glob MD_BYTES: int = 200000;

def:pub modelShort(model: str) -> str;
def:pub modelOptions -> list[list[str]];
def:pub stepsOf(agent: AgentView, steps: list[StepView]) -> list[StepView];
def:pub countText(n: int) -> str;

async def:pub readSkill(file: any) -> str;
def:pub downloadSkill(name: str, text: str);

async def:pub saveAgentEdits(id: str, changes: dict[str, any]) -> dict[str, any];
