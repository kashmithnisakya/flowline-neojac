"""The Settings window's sections, the event that opens it on one, and how an old
address names a section."""

glob:pub SETTINGS_EVENT: str = "flowline:settings",
         SETTINGS_PATHS: list[str] = ["/workspace", "/github"],
         NEW_PROJECT_LINK: str = "/workspace?tab=projects&new=1";

glob:pub SETTINGS_GROUPS: list[list[str]] = [
    ["workspace", "Workspace"],
    ["browser", "This browser"],
    ["you", "You"],
];

glob:pub SETTINGS_SECTIONS: list[list[str]] = [
    ["general", "General", "workspace", "name organization rename"],
    ["projects", "Projects", "workspace", "rename archive repository"],
    ["roles", "Flow line & roles", "workspace", "roles steps owners flow line"],
    [
        "ai",
        "AI",
        "workspace",
        "agents claude codex anthropic openai key token limit what is sent",
    ],
    ["github", "GitHub", "workspace", "issues pull requests repositories sync"],
    ["mcp", "MCP", "workspace", "tokens client server access"],
    ["appearance", "Appearance", "browser", "theme dark light system"],
    ["account", "Account", "you", "email sign out"],
];

glob OLD_TABS: dict[str, str] = {
    "organization": "general",
    "people": "general",
    "preferences": "appearance",
    "key": "ai",
    "models": "ai",
};

def:pub openSettings(section: str = "", ask: str = "");
def:pub sectionNamed(tab: str) -> str;
def:pub sectionLabel(section: str) -> str;
def:pub onSettingsAddress -> bool;
def:pub askedSettings(path: str, search: str) -> str;
def:pub settingsLink(e: any);
