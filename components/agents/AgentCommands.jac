"""The commands an agent's edit runs may use without asking: a list to read, lines to edit, and a Save of its own."""

def focusLater(id: str);

def:pub AgentCommands(
    agent: AgentView, places: list[str], onSave: Callable[[list[str]], any]
) -> JsxElement;
