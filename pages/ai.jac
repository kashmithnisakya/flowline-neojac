"""The Agents page, at /ai: whether the agents run, as one bar, then the role agents or their activity."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000,
     KEPT_STATES: list[str] = ["on", "no-key", "refused", "no-host", "no-secrets"];
def tabFromAddress -> str;

def keptShape -> dict[str, any];

def keepShape(state: str, quiet: bool, runner: str);

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
