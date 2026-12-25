"""Setup's one card: the workspace's name, its first project, and the flow line it will get."""

glob FIELD_LABEL: str = "text-ui font-medium";

def:pub SetupCard(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    steps: list[dict[str, any]],
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement;
