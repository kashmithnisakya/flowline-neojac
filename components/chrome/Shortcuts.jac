"""The app-wide keys: one opens the command palette and one toggles Ask. It renders nothing."""

import from "react" { useEffect }

glob QUIET_PATHS: list[str] = ["/", "/login", "/auth/callback", "/setup"];

def:pub Shortcuts(onPalette: Callable[[], any], onAsk: Callable[[], any]) -> JsxElement;
