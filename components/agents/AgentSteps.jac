"""The body of the agent dialog: the one step on screen, out of the five."""

def:pub AgentSteps(
    step: int,
    editing: bool,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    models: list[list[str]],
    handlers: dict[str, any],
) -> JsxElement;
