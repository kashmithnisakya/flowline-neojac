"""The dialog that creates or edits an agent, one short step at a time, with a refusal on the step it is about."""

def:pub AgentDialog(
    open: bool,
    editing: bool,
    step: int,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    repos: list[RepoView],
    models: list[list[str]],
    sandbox: bool,
    refused: str,
    saving: bool,
    handlers: dict[str, any],
) -> JsxElement;
