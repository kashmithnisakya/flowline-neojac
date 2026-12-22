"""The head of a skill file: whose it is, whose words it holds, Edit or Save, its menu, and the agent and model it runs on."""

def:pub SkillHead(
    agent: AgentView,
    editing: bool,
    dirty: bool,
    saving: bool,
    onBack: Callable[[], any],
    onEdit: Callable[[], any],
    onReplace: Callable[[str], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
    onModel: Callable[[str], any],
    onChoose: Callable[[], any],
) -> JsxElement;
