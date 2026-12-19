"""The chat panel: a docked column from 1280 px, a sheet below, with the conversation, its history and the composer."""

import from "sonner" { toast }
import from "react" { useEffect }

glob POLL_MS: int = 1500;

def:pub ChatDock(
    open: bool = False,
    onOpenChange: Callable[[bool], any] = None,
    docked: bool = False,
    narrow: bool = False,
) -> JsxElement;
