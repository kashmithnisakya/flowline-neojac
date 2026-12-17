"""The body of the agent dialog: the one step on screen, by its name."""

def:pub AgentSteps(
    at: str,
    editing: bool,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    repos: list[RepoView],
    models: list[list[str]],
    sandbox: bool,
    handlers: dict[str, any],
) -> JsxElement;
