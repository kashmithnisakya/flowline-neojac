"""The roles beside the skill file: each with its steps, a chip while it works, and its agent's switch."""

def:pub RoleList(
    agents: list[AgentView],
    steps: list[StepView],
    picked: str,
    unsaved: list[str],
    busyId: str,
    blockedBy: str,
    onPick: Callable[[str], any],
    onToggle: Callable[[str, bool], any],
) -> JsxElement;
