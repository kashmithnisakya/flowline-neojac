"""The app-wide keys: the command palette, the chat, Settings and the list of keys. It renders nothing."""

import from "react" { useEffect }

glob QUIET_PATHS: list[str] = ["/", "/login", "/auth/callback", "/setup"],
     KEYS_EVENT: str = "flowline:keys";

def:pub Shortcuts(
    onPalette: Callable[[], any],
    onChat: Callable[[], any],
    onKeys: Callable[[bool], any],
    onSettings: Callable[[], any],
) -> JsxElement;
