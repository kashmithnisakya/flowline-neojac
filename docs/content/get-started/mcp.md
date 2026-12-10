# Connect an AI client

Flowline is an MCP server: an AI client that speaks the
[Model Context Protocol](https://modelcontextprotocol.io) (Claude Code, Claude
Desktop, Cursor and others) can read a workspace's board and add, change and
move its tasks. Nothing needs installing and no setting switches it on. You
make a token, and give the client the address and the token.
{ .fl-lede }

## What a client can do

| With a `Read only` token | With a `Read and write` token, also |
| --- | --- |
| Read the projects, people and flow line (`get_workspace`, `get_flow_line`) | Add a task (`create_task`) |
| Read a project's board (`get_board`) | Change a task's fields (`update_task`) |
| Search and page tasks (`list_tasks`) | Move a task to another step (`move_task`) |
| Read one task in full (`get_task`) | Add, tick and reword checklist items (`add_checklist_item`, `set_checklist_item`) |

A client cannot delete anything, and cannot change people, projects, the flow
line or settings. What it does goes through the same rules as the app: a step
that needs a due date refuses a move without one and says so, and every move
is in the activity log.

## Connect

1.  **Make a token.** Open **Workspace**, then **MCP**, and choose **New
    token**. Name it after where it will live (`Claude on my laptop`) and
    pick its access. Start with `Read only`.

2.  **Copy it.** The token is shown once. Flowline keeps only a digest of it,
    so a lost token is revoked and replaced, not recovered.

3.  **Give it to the client**, with the address the same section shows (your
    Flowline address followed by `/mcp`).

    === "Claude Code"

        ```bash
        claude mcp add --transport http flowline https://flowline.example.com/mcp \
          --header "Authorization: Bearer flw_..."
        ```

    === "A client configured by JSON"

        ```json
        {
          "mcpServers": {
            "flowline": {
              "type": "http",
              "url": "https://flowline.example.com/mcp",
              "headers": { "Authorization": "Bearer flw_..." }
            }
          }
        }
        ```

    === "Any other client"

        Choose the HTTP transport (also called Streamable HTTP), give the
        address, and send the token as the `Authorization` header:
        `Bearer flw_...`. There is no sign-in page to pass: the token is the
        whole of it.

4.  **Ask for something.** "What is blocked in Flowline?" makes the client
    call `get_workspace` and `list_tasks`.

## Revoke

**Workspace**, **MCP**, then **Revoke** on the token's row. The client loses
access at its next call. The row also shows when the token was last used.

## Limits

| Limit | Value |
| --- | --- |
| Tokens a workspace | 20 |
| Calls a minute, each token | 120, then `429` with `Retry-After` |
| A request's size | 1 MiB |

## For whoever runs the server

There is nothing to configure. `/mcp` is a path of the web app, on the same
port, so whatever serves the app serves it.

A request that carries an `Origin` header (a browser's, and some desktop
clients') is refused unless the origin is the app's own. Name any other to
accept, comma-separated:

```bash
FLOWLINE_MCP_ORIGINS=https://tools.example.com,vscode-file://vscode-app
```

Most clients send no `Origin` and need no entry. A client that runs in a
browser tab on another site needs more than an entry: the browser asks first
with a CORS preflight, which Flowline does not answer, so the gateway in front
has to.

The full protocol reference, each tool's walker and every error is on
[MCP server](../api/mcp.md).
