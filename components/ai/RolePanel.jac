"""The AI page's responsibilities: one block per role, with its lines, add buttons and editor."""

import from "@jac/runtime" { Link }

def:pub RolePanel(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    aiEnabled: bool,
    onChanged: Callable[[], any],
) -> JsxElement;
