"""A task's AI reviews in the task sheet: the newest run, the earlier ones behind a click, polled while one is open."""

import from "react" { useEffect }
glob POLL_RUNS_MS: int = 5000;

def runName(key: str) -> str;

def anyOpen(list_: list[AgentRunView]) -> bool;

def:pub AgentRuns(
    taskId: str, refreshKey: str = "", onSettled: Callable[[], any] = None
) -> JsxElement;
