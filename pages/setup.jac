"""The setup wizard: name the workspace and first project, add people, choose how work moves."""

import from "@jac/runtime" { navigate }
def rememberPeopleStep(project: str);

def peopleStepDone(project: str) -> bool;

def:pub page -> JsxPage;
