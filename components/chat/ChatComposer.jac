"""The chat's composer: a message that grows as it is typed, the new chat's repository chip, and Send."""

glob SEND_PATH: str = "M8 12.5V3.5M4 7.5 8 3.5l4 4";

def:pub ChatComposer(
    draft: str,
    busy: bool,
    fresh: bool,
    withRepo: bool,
    onDraft: Callable[[str], any],
    onRepo: Callable[[bool], any],
    onSend: Callable[[], any],
) -> JsxElement;
