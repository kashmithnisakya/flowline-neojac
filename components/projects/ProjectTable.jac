"""Projects as rows: what each is, its repository and how much work is open; a row opens
its Settings tab."""

def:pub ProjectTable(
    projects: list[Project],
    repos: list[RepoView],
    openCounts: dict[str, int],
    countsReady: bool,
    onOpen: Callable[[Project], any],
    onCreate: Callable[[], any] = None,
    placeholder: int = 0,
) -> JsxElement;
