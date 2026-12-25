"""One repository in the GitHub panel: its name over its project, and a switch per automation."""

glob:pub REPO_COLS: str = "grid grid-cols-[minmax(0,1fr)_repeat(5,72px)] items-center gap-x-3 px-4";

def RepoSwitch(label: str, repo: str, checked: bool, onFlip: Callable[[bool], any]) -> JsxElement;

def:pub GithubRepoRow(
    repo: RepoView,
    onOpen: Callable[[str], any],
    onSync: Callable[[str, bool], any],
    onDone: Callable[[str, bool], any],
    onClose: Callable[[str, bool], any],
    onLabels: Callable[[str, bool], any],
    onIssue: Callable[[str, bool], any],
) -> JsxElement;
