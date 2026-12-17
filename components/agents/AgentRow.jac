"""One agent as a row: its name, role, when it wakes, its model and its switch, canvas, edit and delete."""

import from "@jac/runtime" { Link }

def:pub AgentRow(
    agent: AgentView,
    roleName: str,
    steps: list[StepView],
    models: list[list[str]],
    sandbox: bool,
    busy: bool,
    onToggle: Callable[[bool], any],
    onEdit: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement;
