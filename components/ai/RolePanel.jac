"""The AI page's responsibilities: one table of roles, the steps each owns, and a switch per responsibility."""

import from "@jac/runtime" { Link }

def lineOrder(steps: list[StepView]) -> list[StepView];

def:pub RolePanel(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    aiEnabled: bool,
    loading: bool,
    rowsHint: int,
    tallHint: int,
    onChanged: Callable[[], any],
) -> JsxElement;
