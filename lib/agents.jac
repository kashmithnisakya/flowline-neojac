"""Agents in the browser: the state they are in and its words, their steps, model and skill file, and the one save."""

import from stdjac { decode }

glob MD_BYTES: int = 200000,
     READ_NOW: str = "You can read and edit their skill files now.";

obj:pub AgentsWords {
    has title: str,
        note: str,
        caption: str,
        act: str = "";
}

def:pub agentsState(started: bool, keys: AiKeys, runsToday: int, dailyLimit: int) -> str;
def:pub nextDay -> str;
def:pub agentsWords(state: str, maker: str, dailyLimit: int, dailyTokens: int) -> AgentsWords;
def:pub keyTerms(maker: str) -> str;

def:pub modelShort(model: str) -> str;
def:pub modelOptions -> list[list[str]];
def:pub stepsOf(agent: AgentView, steps: list[StepView]) -> list[StepView];
def:pub countText(n: int) -> str;

async def:pub readSkill(file: any) -> str;
def:pub downloadSkill(name: str, text: str);

async def:pub saveAgentEdits(id: str, changes: dict[str, any]) -> dict[str, any];
