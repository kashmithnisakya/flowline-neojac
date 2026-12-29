"""The setup wizard's only chrome: the mark, the workspace name, the signed-in email and
Sign out."""

def:pub SetupBar(
    orgName: str, account: str, onSignOut: Callable[[], any]
) -> JsxElement;
