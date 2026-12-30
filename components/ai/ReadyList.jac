"""Ready for agents: each thing an agent needs here, ticked by what is true, with a
button by what is missing."""

def:pub ReadyList(
    items: list[ReadyItem],
    elsewhere: str,
    onAct: Callable[[str], any],
    loading: bool = False,
) -> JsxElement;
