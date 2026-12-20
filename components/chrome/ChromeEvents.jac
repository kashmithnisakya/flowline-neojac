"""The window events the chrome follows: a rename, a theme change, opening or flipping the chat, the viewport bands."""

import from "react" { useEffect }

def:pub ChromeEvents(
    onRenamed: Callable[[str], any],
    onTheme: Callable[[], any],
    onChat: Callable[[], any],
    onFlip: Callable[[], any],
    onWide: Callable[[bool], any],
    onNarrow: Callable[[bool], any],
) -> JsxElement;
