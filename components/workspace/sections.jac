"""The Workspace page's sections in rail order, and how the address names one."""

glob:pub SECTIONS: list[list[str]] = [
    ["organization", "Organization"],
    ["people", "People"],
    ["projects", "Projects"],
    ["roles", "Roles"],
    ["github", "GitHub"],
    ["mcp", "MCP"],
    ["preferences", "Preferences"],
];
def:pub askedSection(path: str, search: str) -> str;
def:pub currentFromAddress -> str;
