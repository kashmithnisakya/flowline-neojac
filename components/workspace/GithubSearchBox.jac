"""The search box of a repository's list, which searches only on Enter."""

def:pub GithubSearchBox(
    label: str,
    draft: str,
    committed: str,
    onDraft: Callable[[str], any],
    onRun: Callable[[], any],
    onClear: Callable[[], any],
) -> JsxElement;
