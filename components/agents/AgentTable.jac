"""The role agents as a table under one header: the role, its steps, the agent, its model, today and its switch."""

def:pub AgentTable(
    agents: list[AgentView],
    steps: list[StepView],
    sandbox: bool,
    picked: str,
    busyId: str,
    loading: bool,
    onPick: Callable[[str], any],
    onToggle: Callable[[str, bool], any],
) -> JsxElement;
