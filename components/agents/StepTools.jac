"""Step 3 of the agent dialog: the agent's responsibilities, its access and the tools that access allows."""

def:pub StepTools(
    draft: dict[str, any],
    onToggleDuty: Callable[[str], any],
    onAccess: Callable[[str, bool], any],
    onToggleTool: Callable[[str], any],
    onField: Callable[[str, any], any],
) -> JsxElement;
