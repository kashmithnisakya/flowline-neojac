"""The Brief node's setting: what the agent is asked to do, and the words a run fills in from the task."""

glob VARS: list[str] = ["{task.title}", "{task.notes}", "{step.name}"];

def:pub InspectPrompt(text: str, onText: Callable[[str], any]) -> JsxElement;
