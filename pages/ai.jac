"""The AI page, at /ai: the state card, agents, models and keys, the workspace's runs and each role's responsibilities."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000;
def tabFromAddress -> str;

def keptShape -> dict[str, any];

def keepShape(word: str, count: int, tall: int);

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
