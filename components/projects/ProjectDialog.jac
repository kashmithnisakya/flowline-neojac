"""The dialog that creates a project, with a repository to link, or renames one."""

def:pub ProjectDialog(
    open: bool,
    editing: bool,
    name: str,
    description: str,
    saving: bool,
    onName: Callable[[str], any],
    onDescription: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    repoDraft: str = "",
    onRepoDraft: Callable[[str], any] = None,
) -> JsxElement;
