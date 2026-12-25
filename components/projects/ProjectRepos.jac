"""A project's repositories in its dialog: which one is the main one, and Remove."""

def:pub ProjectRepos(
    repos: list[RepoView],
    mainRepo: str,
    onMain: Callable[[str], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
