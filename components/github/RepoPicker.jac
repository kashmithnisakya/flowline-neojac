"""Browses the repositories the installation was granted, and adds one to the workspace."""

def:pub RepoPicker(
    open: bool,
    query: str,
    rows: list[GhRepoRow],
    loading: bool,
    projects: list[Project],
    projectId: str,
    attaching: str,
    onQuery: Callable[[str], any],
    onProject: Callable[[str], any],
    onAttach: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    hasMore: bool = False,
    loadingMore: bool = False,
    onMore: Callable[[], any] = None,
) -> JsxElement;
