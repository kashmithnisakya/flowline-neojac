impl McpTokenMade(token: str, address: str) -> JsxElement {
    command = "claude mcp add --transport http flowline "
        + address
        + " --header \"Authorization: Bearer "
        + token
        + "\"";
    return <div className="grid gap-4 py-2">
        <div className="grid gap-2">
            <Label>Token</Label>
            <CopyLine
                value={token}
                label="Copy the token"
                said="Token copied"
                wrap={True}
            />
        </div>
        <div className="grid gap-2">
            <Label>Address</Label>
            <CopyLine value={address} label="Copy the address" said="Address copied" />
        </div>
        <div className="grid gap-2">
            <Label>Claude Code</Label>
            <CopyLine value={command} label="Copy the command" said="Command copied" />
            <p className="meta">
                Any MCP client works: give it the address, and the token as a bearer token.
            </p>
        </div>
    </div>;
}
