"""A coding run in the browser: its words, the events read so far, and those events as a plan and a timeline."""

import from stdjac { decode }

glob EVENTS_AT_ONCE: int = 500;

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

def:pub codingStatus(run: AgentRunView) -> str;
def:pub codingLine(run: AgentRunView) -> str;
def:pub codingAgent(key: str) -> str;
def:pub leadOf(summary: str) -> str;
def:pub sameWords(one: str, other: str) -> bool;
async def:pub eventsAfter(runId: str, after: int) -> RunEventPage;
def:pub mergeEvents(held: list[RunEventView], fresh: list[RunEventView]) -> list[RunEventView];
def:pub planOf(rows: list[RunEventView], attempt: int) -> list[PlanEntry];
def:pub timeline(rows: list[RunEventView]) -> list[RunMoment];
