"""Agents in the browser: the state they are in and its words, their coding agent, steps
and skill file, and the one save."""

import from stdjac { decode }

glob MD_BYTES: int = 200000,
     READ_NOW: str = "You can read and edit their skill files now.",
     CHAT_AGENT: str = "claude",
     ON_ITS_OWN: str = " (on a project that runs on its own)";

obj:pub AgentsWords {
    has title: str,
        note: str,
        caption: str,
        act: str = "";
}

def:pub makerOf(runner: str) -> dict[str, any];
def:pub keyOf(keys: AiKeys | None, runner: str) -> ProviderView | None;
def:pub keyTrouble(keys: AiKeys | None, runner: str) -> str;

def:pub agentsState(
    started: bool, runner: str, keys: AiKeys, runsToday: int, dailyLimit: int
) -> str;
def:pub nextDay -> str;
def:pub agentsWords(
    state: str, runner: str, onIt: int, total: int, dailyLimit: int, dailyTokens: int
) -> AgentsWords;
def:pub editTerms(runner: str) -> str;
def:pub keyTerms(maker: str) -> str;
def:pub chatNote(keys: AiKeys | None, runner: str) -> str;

def:pub countWord(n: int) -> str;
def:pub whoRuns(onIt: int, total: int) -> str;
def:pub willRun(runner: str, role: str, total: int) -> str;

def:pub modelShort(model: str) -> str;
def:pub modelOptions(runner: str) -> list[list[str]];
def:pub modelOfAll(agents: list[AgentView], runner: str) -> str;
def:pub runsOn(runner: str, model: str) -> str;
def:pub stepsOf(agent: AgentView, steps: list[StepView]) -> list[StepView];
def:pub editPlaces(agent: AgentView, steps: list[StepView]) -> list[str];
def:pub placesText(places: list[str]) -> str;
def:pub answeredOn(places: list[str]) -> bool;
def:pub commandLines(text: str) -> list[str];
def:pub commandsProblem(lines: list[str]) -> str;
def:pub countText(n: int) -> str;
def:pub askedAgent -> str;

async def:pub readSkill(file: any) -> str;
def:pub downloadSkill(name: str, text: str);

async def:pub saveAgentEdits(id: str, changes: dict[str, any]) -> dict[str, any];
