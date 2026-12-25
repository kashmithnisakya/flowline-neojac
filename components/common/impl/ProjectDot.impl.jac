impl projectDot(i: int) -> str {
    return DOTS[i % len(DOTS)];
}

impl projectTone(projects: list[Project], id: str) -> int {
    known: list[Project] = cachedProjects();
    pool = known if len([p for p in known if jid(p) == id]) > 0 else projects;
    order = [p for p in pool];
    order.sort(key=lambda (p: Project) { jid(p) });
    order.sort(key=lambda (p: Project) { p.name.lower() });
    order.sort(key=lambda (p: Project) { p.created_at });
    for (at, p) in enumerate(order) {
        if jid(p) == id {
            return at;
        }
    }
    return 0;
}

impl ProjectDot(i: int = 0, className: str = "") -> JsxElement {
    return <span
        aria-hidden="true"
        className={"size-2.5 shrink-0 rounded-[3px] " + projectDot(i) + " " + className}
    />;
}
