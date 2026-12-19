"""An agent's canvas: its six nodes, where each sits by default, what each says and how an arrow joins two."""

glob:pub NODE_W: float = 190.0,
         NODE_H: float = 84.0,
         CANVAS_W: float = 1100.0,
         CANVAS_H: float = 420.0,
         NODE_TITLES: dict[str, str] = {
             "when": "When",
             "brief": "Brief",
             "agent": "ACP agent",
             "allowed": "Allowed",
             "ask": "Ask",
             "result": "Result",
         },
         NODE_SPOTS: dict[str, list[int]] = {
             "when": [32, 40],
             "brief": [282, 40],
             "agent": [532, 40],
             "allowed": [532, 230],
             "ask": [282, 230],
             "result": [32, 230],
         },
         FIXED_NODES: list[str] = ["when", "ask", "result"];

def:pub layoutOf(c: Canvas) -> list[dict[str, any]];
def:pub positionsOf(nodes: list[dict[str, any]]) -> Canvas;
def:pub findNode(nodes: list[dict[str, any]], id: str) -> dict[str, any];
def:pub roleName(roles: list[RoleView], id: str) -> str;
def:pub nodeText(
    key: str, a: AgentView, draft: dict[str, any], steps: list[StepView], repos: list[RepoView]
) -> str;
def:pub fixedLines(
    key: str, a: AgentView, steps: list[StepView], roles: list[RoleView]
) -> list[str];
def:pub edgePath(f: dict[str, any], t: dict[str, any]) -> str;
