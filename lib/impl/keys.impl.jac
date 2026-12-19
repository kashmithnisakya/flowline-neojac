impl modKey -> str {
    nav: any = navigator;
    platform = str(nav.platform or nav.userAgent or "");
    return "⌘" if "Mac" in platform or "iP" in platform else "Ctrl ";
}

impl keyName(combo: str) -> str {
    if combo[:4] == "mod+" {
        return modKey() + SHOWN.get(combo[4:], combo[4:]);
    }
    return SHOWN.get(combo, combo);
}

impl keySpoken(combo: str) -> str {
    held = "";
    pressed = combo;
    if combo[:4] == "mod+" {
        held = "Command " if modKey() == "⌘" else "Control ";
        pressed = combo[4:];
    }
    return held + SPOKEN.get(pressed, pressed);
}

impl keyHint(label: str, combo: str) -> str {
    return label + " (" + keyName(combo) + ")";
}

impl typingIn(target: any) -> bool {
    if not target {
        return False;
    }
    tag = str(getattr(target, "tagName", "") or "").lower();
    return tag == "input"
        or tag == "textarea"
        or tag == "select"
        or bool(getattr(target, "isContentEditable", False));
}

impl rowsOf(group: str) -> list[list[str]] {
    return [row for row in KEY_ROWS if row[0] == group];
}

impl touchOnly -> bool {
    w: any = window;
    return bool(w.matchMedia("(pointer: coarse)").matches);
}
