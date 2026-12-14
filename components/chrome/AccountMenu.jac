"""The account menu: who is signed in, the theme and Sign out."""

def:pub AccountMenu(
    orgName: str,
    account: str,
    themeChoice: str,
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
    card: bool = False,
) -> JsxElement;
