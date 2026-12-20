"""The chat's composer: one line for the message, on a new chat the chip that adds the repository, and Send."""

glob SEND_PATH: str = "M3 8h9.5M9 4.5 12.5 8 9 11.5";

def:pub ChatComposer(
    draft: str,
    busy: bool,
    fresh: bool,
    withRepo: bool,
    onDraft: Callable[[str], any],
    onRepo: Callable[[bool], any],
    onSend: Callable[[], any],
) -> JsxElement;
