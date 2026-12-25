"""One access token in the MCP section's list: its name, scope, last four characters and when it was last used."""

def:pub McpTokenRow(
    token: AccessTokenView, onRevoke: Callable[[AccessTokenView], any]
) -> JsxElement;
