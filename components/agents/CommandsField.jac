"""An agent's allowed commands as the lines they are written in, with how a line is matched and how many there are."""

def:pub CommandsField(
    agent: AgentView,
    text: str,
    count: int,
    problem: str,
    saving: bool,
    onText: Callable[[str], any],
) -> JsxElement;
