"""The repositories the workspace reads, as a rail that picks which one the pane beside it shows."""

def:pub RepoRail(
    repos: list[RepoView],
    selected: str,
    onSelect: Callable[[str], any],
    onAdd: Callable[[], any],
    placeholder: int = 0,
) -> JsxElement;
