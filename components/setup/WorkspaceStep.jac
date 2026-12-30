"""Setup's first step: the workspace's name and its first project."""

def:pub WorkspaceStep(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement;
