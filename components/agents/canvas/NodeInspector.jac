"""The panel beside an agent's canvas: the picked node's setting to edit, or what a read-only node means."""

def:pub NodeInspector(
    agent: AgentView,
    draft: dict[str, any],
    item: dict[str, any],
    steps: list[StepView],
    roles: list[RoleView],
    repos: list[RepoView],
    onField: Callable[[str, any], any],
) -> JsxElement;
