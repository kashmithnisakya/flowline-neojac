"""The Agents page, at /ai: whether the agents run, as one bar, then the role agents,
their activity or their settings."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000,
     KEPT_STATES: list[str] = [
         "on",
         "no-key",
         "refused",
         "no-host",
         "no-secrets",
         "paused",
     ];
def tabFromAddress -> str;

def keyFromAddress -> str;

def keptShape -> dict[str, any];

def keepShape(state: str, quiet: bool, runner: str);

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
