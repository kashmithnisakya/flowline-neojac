"""The roles beside the skill file: when their agents start, then each role with its steps and a chip while it works."""

def:pub RoleList(
    agents: list[AgentView],
    steps: list[StepView],
    picked: str,
    unsaved: list[str],
    caption: str,
    onPick: Callable[[str], any],
) -> JsxElement;
