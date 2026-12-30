"""The workspace menu: the workspace's name and the email inside it, Settings,
Appearance, help and Sign out."""

glob TILE: str = "inline-flex size-[22px] shrink-0 items-center justify-center "
    "rounded-md bg-foreground text-meta font-bold text-background";

def:pub WorkspaceMenu(
    orgName: str,
    account: str,
    themeChoice: str,
    mod: str,
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
    top: bool = False,
) -> JsxElement;
