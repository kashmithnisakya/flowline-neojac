impl RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    names: list[str],
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement {
    tone = "done" if done else ("late" if late else "open");
    css = spanStyle(first, last, win["origin"], win["total"]);
    if blocked and not done {
        css["backgroundImage"] = HATCH + ", " + FILL;
    } elif tone == "open" {
        css["backgroundImage"] = FILL;
    }
    edges = ("rounded-l-md " if first >= win["fromDate"] else "")
        + ("rounded-r-md " if last <= win["lastDay"] else "");
    return <span
        className={"@container pointer-events-none absolute top-1.5 max-lg:top-2 flex h-7 items-center border bg-bg-surface px-px " + edges + ("border-danger" if late else "border-text-tertiary/80")}
        style={css}
        data-roadmap-bar={tone}
        aria-hidden="true"
    ><BarPeople names={names} /></span>;
}
