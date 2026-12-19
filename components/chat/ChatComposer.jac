"""The chat's composer: one line for the message, Send, and on a new chat the switch that adds the repository."""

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
