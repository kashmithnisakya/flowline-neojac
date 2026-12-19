"""The AI page, at /ai: the state card, then agents, models and keys, and the workspace's runs."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000;
def tabFromAddress -> str;

def keptShape -> dict[str, any];

def keepShape(word: str);

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
