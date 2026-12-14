"""The settings of a canvas's Tool node: which tool, what it does, and a note when the agent's access does not cover it."""

def:pub InspectTool(tool: str, access: dict[str, bool], onTool: Callable[[str], any]) -> JsxElement;
