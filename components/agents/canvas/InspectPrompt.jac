"""The settings of a canvas's Prompt node: its text and the variables that can go in it."""

glob VARS: list[str] = ["{task.title}", "{task.notes}", "{pr.diff}", "{step.name}"];

def:pub InspectPrompt(text: str, model: str, onText: Callable[[str], any]) -> JsxElement;
