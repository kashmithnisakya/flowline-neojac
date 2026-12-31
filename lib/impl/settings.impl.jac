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

impl settingsLink(e: any) {
    if e.defaultPrevented
        or int(e.button) != 0
        or e.metaKey
        or e.ctrlKey
        or e.shiftKey
        or e.altKey
    {
        return;
    }
    w: any = window;
    a: any = e.target.closest("a[href]") if e.target and e.target.closest else None;
    if not a or str(a.target) == "_blank" or str(a.origin) != str(w.location.origin) {
        return;
    }
    if str(a.pathname) not in SETTINGS_PATHS {
        return;
    }
    e.preventDefault();
    params: any = new(w.URLSearchParams, str(a.search));
    if str(params.get("tab") or "") in MOVED_TABS {
        navigate("/ai?tab=settings");
        return;
    }
    openSettings(
        askedSettings(str(a.pathname), str(a.search)),
        "new" if params.get("new") else "",
    );
}
