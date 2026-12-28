"""The head of an agent's allowed commands: where they apply, what happens to any other, and Edit or Save."""

def:pub CommandsHead(
    agent: AgentView,
    places: list[str],
    editing: bool,
    dirty: bool,
    saving: bool,
    onEdit: Callable[[], any],
    onLeave: Callable[[], any],
    onSave: Callable[[], any],
) -> JsxElement;
