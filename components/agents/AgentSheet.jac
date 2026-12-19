"""The sheet that edits a role's agent: its brief, its model, its repository and the commands it may run."""

def modelOptions -> list[list[str]];

def:pub AgentSheet(
    open: bool,
    draft: dict[str, any],
    repos: list[RepoView],
    refused: str,
    saving: bool,
    onField: Callable[[str, any], any],
    onSave: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement;
