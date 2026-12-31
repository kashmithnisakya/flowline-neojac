"""The body of a project's Settings tab: its groups on the left, Ready for agents on the
right."""

def:pub ProjectSettings(
    project: Project,
    repos: list[RepoView],
    connected: bool,
    items: list[ReadyItem],
    asks: int,
    onChanged: Callable[[], any],
    onAct: Callable[[str], any],
) -> JsxElement;
