"""The window events the chrome follows: a workspace rename, a theme change, the palette's Ask, and the viewport bands."""

import from "react" { useEffect }

def:pub ChromeEvents(
    onRenamed: Callable[[str], any],
    onTheme: Callable[[], any],
    onAsk: Callable[[], any],
    onWide: Callable[[bool], any],
    onNarrow: Callable[[bool], any],
) -> JsxElement;
