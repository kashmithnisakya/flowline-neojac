impl dueAt(first: str, last: str, due: str, win: dict[str, any]) -> str {
    origin: int = win["origin"];
    total: int = win["total"];
    a = dayNumber(first) - origin;
    b = dayNumber(last) - origin + 1;
    a = 0 if a < 0 else a;
    b = total if b > total else b;
    part = (dayNumber(due) - origin + 1 - a) * 100.0 / (b - a if b > a else 1);
    part = 0.0 if part < 0 else (100.0 if part > 100 else part);
    return str(part) + "%";
}

impl RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    text: str = "",
    due: str = "",
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement {
    tone = "done" if done else ("late" if late else "open");
    css = spanStyle(first, last, win["origin"], win["total"]);
    fill = "bg-bg-surface border-border";
    if tone == "done" {
        css["backgroundColor"] = "color-mix(in srgb, var(--bg-surface) 50%, "
            "var(--card))";
        css["borderColor"] = "color-mix(in srgb, var(--border) 50%, var(--card))";
        fill = "text-text-tertiary";
    } elif tone == "late" {
        at = dueAt(first, last, due, win) if due else "0%";
        css["backgroundImage"] = "linear-gradient(90deg, var(--bg-surface) 0 "
            + at
            + ", transparent "
            + at
            + "), "
            + LATE_HATCH;
        css["borderColor"] = "color-mix(in srgb, var(--danger) 45%, var(--border))";
        fill = "bg-card";
    } elif blocked {
        css["backgroundImage"] = HATCH;
    }
    edges = ("rounded-l-md " if first >= win["fromDate"] else "")
        + ("rounded-r-md " if last <= win["lastDay"] else "");
    return <span
        className={"pointer-events-none absolute top-1.5 max-lg:top-2 flex h-7 items-center border " + edges + fill}
        style={css}
        data-roadmap-bar={tone}
        aria-hidden="true"
    >
        <span
            className="min-w-0 truncate px-2 text-meta text-text-primary"
            data-bar-text=""
        >{text}</span>
    </span>;
}
