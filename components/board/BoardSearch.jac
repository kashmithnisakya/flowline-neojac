"""The board's title filter, which matches a title or an issue or pull request
number."""

def:pub BoardSearch(
    query: str, onQuery: Callable[[str], any], className: str = ""
) -> JsxElement;
