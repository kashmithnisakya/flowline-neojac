"""The repositories the workspace reads, a card each, and the button that adds one."""

def:pub GithubRepoList(
    repos: list[RepoView], onOpen: Callable[[str], any], onAdd: Callable[[], any]
) -> JsxElement;
