"""The Agents page, at /ai: the AI switch as one row, then the role agents or their activity."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000;
def tabFromAddress -> str;

def keptShape -> dict[str, any];

def keepShape(word: str);

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
