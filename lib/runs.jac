"""A coding run in the browser: its words, the events read so far, and those events as a
plan and a timeline."""

import from stdjac { decode }

glob EVENTS_AT_ONCE: int = 500,
     ANSWER_WORDS: dict[str, str] = {
         "allow_once": "Allow once",
         "allow_always": "Always allow",
         "reject_once": "Refuse",
         "reject_always": "Always refuse",
     };

obj:pub PlanEntry {
    has text: str = "",
        status: str = "pending";
}

obj:pub RunMoment {
    has key: str,
        kind: str,
        row: RunEventView,
        text: str = "";
}

def:pub anyOpen(runs: list[AgentRunView]) -> bool;
def:pub codingStatus(run: AgentRunView) -> str;
def:pub codingLine(run: AgentRunView) -> str;
def:pub codingAgent(key: str) -> str;
def:pub asksFirst(key: str) -> bool;
def:pub leadOf(summary: str) -> str;
def:pub answerWord(option: AskOption) -> str;
def:pub askWord(asked: RunAsk, option: AskOption) -> str;
def:pub answerOf(asked: RunAsk, optionId: str) -> str;
def:pub askTitle(asked: RunAsk) -> str;
def:pub clockAt(iso: str) -> str;
def:pub costText(usd: float) -> str;
def:pub shortTime(seconds: int) -> str;
def:pub workedSeconds(run: AgentRunView, clock: float) -> int;
def:pub timeFact(run: AgentRunView, clock: float, running: bool) -> str;
def:pub costFact(run: AgentRunView, running: bool) -> str;
def:pub runFacts(run: AgentRunView, clock: float) -> list[str];
def:pub stampAt(iso: str) -> str;
async def:pub answerAsk(runId: str, ref: str, option: str) -> str;
async def:pub actOn(runId: str, retry: bool) -> bool;
def:pub sameWords(one: str, other: str) -> bool;
async def:pub eventsAfter(runId: str, after: int) -> RunEventPage;
def:pub mergeEvents(
    held: list[RunEventView], fresh: list[RunEventView]
) -> list[RunEventView];
def:pub planOf(rows: list[RunEventView], attempt: int) -> list[PlanEntry];
def:pub timeline(rows: list[RunEventView]) -> list[RunMoment];
