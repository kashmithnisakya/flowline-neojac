impl openSettings(section: str = "", ask: str = "") {
    w: any = window;
    w.dispatchEvent(
        new(w.CustomEvent, SETTINGS_EVENT, {"detail": {"section": section, "ask": ask}})
    );
}

impl sectionNamed(tab: str) -> str {
    wanted = OLD_TABS.get(tab, tab);
    for s in SETTINGS_SECTIONS {
        if s[0] == wanted {
            return wanted;
        }
    }
    return "";
}

impl sectionLabel(section: str) -> str {
    for s in SETTINGS_SECTIONS {
        if s[0] == section {
            return s[1];
        }
    }
    return "Settings";
}

impl onSettingsAddress -> bool {
    return str(window.location.pathname) in SETTINGS_PATHS;
}

impl askedSettings(path: str, search: str) -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, search);
    wanted = sectionNamed(str(params.get("tab") or ""));
    if wanted {
        return wanted;
    }
    if path == "/github" or params.get("view") {
        return "github";
    }
    return "general";
}
