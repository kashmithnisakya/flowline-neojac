"""The agents as a list under one header, or an empty state that says what an agent is."""

def roleNameOf(roles: list[RoleView], id: str) -> str;

def:pub AgentTable(
    agents: list[AgentView],
    roles: list[RoleView],
    steps: list[StepView],
    models: list[list[str]],
    sandbox: bool,
    busyId: str,
    loading: bool,
    onCreate: Callable[[], any],
    onToggle: Callable[[str, bool], any],
    onEdit: Callable[[AgentView], any],
    onDelete: Callable[[AgentView], any],
) -> JsxElement;
