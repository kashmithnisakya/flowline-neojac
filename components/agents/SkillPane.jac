"""The picked role's skill file: read as Markdown, edited as text, over the one line a
skill file cannot change."""

def:pub SkillPane(
    agent: AgentView,
    draft: str | None,
    refused: str,
    saving: bool,
    onBack: Callable[[], any],
    onEdit: Callable[[], any],
    onText: Callable[[str], any],
    onReplace: Callable[[str], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
    onModel: Callable[[str], any],
    onChoose: Callable[[], any],
    places: list[str],
    onCommands: Callable[[list[str]], any],
) -> JsxElement;
