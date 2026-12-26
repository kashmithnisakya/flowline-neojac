"""The repositories the workspace reads, a card each, and the button that adds one."""

def:pub GithubRepoList(
    repos: list[RepoView],
    startStep: str,
    onOpen: Callable[[str], any],
    onAdd: Callable[[], any],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement;
