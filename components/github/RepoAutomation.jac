"""A repository's five automation switches, each saying what it will do and whether it writes to GitHub."""

def:pub RepoAutomation(
    repo: RepoView,
    onSync: Callable[[bool], any],
    onDone: Callable[[bool], any],
    onClose: Callable[[bool], any],
    onLabels: Callable[[bool], any],
    onIssue: Callable[[bool], any],
) -> JsxElement;
