"""The dialog that creates or edits a project, including the repositories attached to it."""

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
    repos: list[RepoView] = [],
    repoDraft: str = "",
    onRepoDraft: Callable[[str], any] = None,
    mainRepo: str = "",
    onMainRepo: Callable[[str], any] = None,
    onRemoveRepo: Callable[[str], any] = None,
    projectId: str = "",
    onItsOwn: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement;
