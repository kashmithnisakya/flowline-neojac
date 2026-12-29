"""Setup's one card: the workspace's name and its first project, beside the flow line it
will get."""

def:pub SetupCard(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    steps: list[StepView],
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement;
