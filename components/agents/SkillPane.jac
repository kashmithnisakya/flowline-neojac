"""The picked role's skill file: read as Markdown, edited as text, over the one line a skill file cannot change."""

glob ALWAYS: str = ("Flowline always adds the task, its step and one rule: read only, change "
    "nothing. The skill file can't change that.");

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
) -> JsxElement;
