"""The AI page, at /ai: the switch, agents, models and keys, the workspace's runs and each role's responsibilities."""

import from "react" { useEffect }
import from "sonner" { toast }

glob POLL_MS: int = 5000;
def tabFromAddress -> str;

def anyLive(rows: list[AgentRunLine]) -> bool;

def:pub page -> JsxPage;
