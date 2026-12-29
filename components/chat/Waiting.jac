"""The line the chat shows while an answer is on its way: what it is doing, how long so
far, and Stop."""

import from "react" { useEffect }

glob WAIT_SHOWN_AFTER: int = 2;

def:pub waitedText(seconds: int) -> str;
def:pub Waiting(
    label: str, onStop: Callable[[], any], roomy: bool = False
) -> JsxElement;
