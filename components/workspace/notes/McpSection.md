# McpSection

The Workspace page's MCP section: the address an outside AI client connects
to and the access tokens it does so with. A token is listed by its name, its
scope and its last four characters; the token itself is shown once, in the
dialog that makes it.

## McpSection

The address is this page's own origin plus /mcp, so it is right wherever the
app is served.

## McpSection.create

The answer's `token` is the only copy there will be: it goes into the dialog's
state and nowhere else, and closing the dialog drops it.
