impl PhoneProject -> JsxElement {
    has projects: list[Project] = cachedProjects(),
        picked: str = currentProject(),
        known: bool = workspaceKnown();

    useEffect(
        lambda -> any {
            w: any = window;
            onView = lambda (e: any) {
                projects = cachedProjects();
                known = True;
            };
            onPick = lambda (e: any) { picked = str(e.detail or ""); };
            w.addEventListener("flowline:workspace", onView);
            w.addEventListener("flowline:project", onPick);
            return lambda {
                w.removeEventListener("flowline:workspace", onView);
                w.removeEventListener("flowline:project", onPick);
            };
        },
        [],
    );

    if not known {
        return <Skeleton className="h-5 w-36 animate-none" />;
    }
    live = [p for p in projects if p.active];
    current = picked if picked in [jid(p) for p in live] else defaultProject(live);
    return <ProjectLine projects={live} project={current} />;
}
