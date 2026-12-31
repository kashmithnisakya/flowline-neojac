"""The repositories setup can link, one picked, and the switch that brings its open
issues in."""

def countWords(row: dict[str, any]) -> str;

def:pub GithubPick(
    rows: list[dict[str, any]],
    picked: str,
    bring: bool,
    onPick: Callable[[str], any],
    onBring: Callable[[bool], any],
) -> JsxElement;
