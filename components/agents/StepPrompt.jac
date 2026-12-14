"""Step 4 of the agent dialog: the prompt that says who the agent is, and its rules."""

glob VARS: list[str] = ["{task.title}", "{task.notes}", "{pr.diff}", "{step.name}"];

def:pub StepPrompt(draft: dict[str, any], onField: Callable[[str, any], any]) -> JsxElement;
