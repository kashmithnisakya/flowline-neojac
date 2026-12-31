"""The one New project dialog: every door opens it over the page it is on, and a saved
project opens on the board."""

import from "sonner" { toast }

def:pub NewProject(
    open: bool, onOpenChange: Callable[[bool], any], onCreated: Callable[[str], any]
) -> JsxElement;
