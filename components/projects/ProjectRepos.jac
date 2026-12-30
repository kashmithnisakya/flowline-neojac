"""A project's repositories on its Settings tab: the one agents clone, Make main, and
Remove."""

def:pub ProjectRepos(
    repos: list[RepoView],
    mainRepo: str,
    onMain: Callable[[str], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
