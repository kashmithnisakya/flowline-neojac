"""The open section of the Settings window, with the workspace lists its Projects, roles and GitHub sections read."""

import from "sonner" { toast }

def:pub SettingsPane(
    section: str,
    ask: str,
    account: str,
    onAsked: Callable[[], any],
    onSignOut: Callable[[], any],
    onLeave: Callable[[], any],
) -> JsxElement;
