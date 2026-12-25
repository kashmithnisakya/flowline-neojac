"""The task sheet's control that creates a GitHub issue from the task, with the repo to file it in."""

def:pub IssueMaker(
    repos: list[RepoView],
    choice: str,
    chosen: str,
    busy: bool,
    disabled: bool,
    onChoice: Callable[[str], any],
    onCreate: Callable[[], any],
) -> JsxElement;
