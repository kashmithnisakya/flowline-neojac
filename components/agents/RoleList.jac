"""The roles beside the skill file: when their agents start, then each with its steps, and its own agent if it has one."""

def:pub RoleList(
    agents: list[AgentView],
    steps: list[StepView],
    picked: str,
    unsaved: list[str],
    caption: str,
    main: str,
    keys: AiKeys | None,
    onPick: Callable[[str], any],
) -> JsxElement;
