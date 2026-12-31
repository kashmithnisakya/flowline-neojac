"""Setup: name the workspace and its first project; Flowline gives it the one flow line
and its roles."""

import from "@jac/runtime" { navigate }
def boardOrder(steps: list[dict[str, any]]) -> list[dict[str, any]];
def templateSteps -> list[StepView];

def:pub page -> JsxPage;
