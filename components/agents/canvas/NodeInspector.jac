"""The panel beside an agent's canvas: the selected node's settings, or the selected connection's delete."""

def:pub NodeInspector(
    agent: AgentView,
    item: dict[str, any],
    edgeOn: bool,
    steps: list[StepView],
    roles: list[RoleView],
    handlers: dict[str, any],
) -> JsxElement;
