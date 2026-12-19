"""The dialog that adds or edits one AI responsibility on a role."""

def:pub ResponsibilityEditor(
    open: bool,
    editing: bool,
    title: str,
    form: dict[str, str],
    picked: list[str],
    steps: list[StepView],
    saving: bool,
    onField: Callable[[str, str], any],
    onToggleStep: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    onDelete: Callable[[], any],
    onClosed: Callable[[Event], any],
) -> JsxElement;
