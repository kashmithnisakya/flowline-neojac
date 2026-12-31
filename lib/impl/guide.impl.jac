impl guideItems(view: any) -> list[GuideItem] {
    items: list[GuideItem] = [];
    if not view or not view["ok"] or not view["guide"] {
        return items;
    }
    guide: any = view["guide"];
    tasks = len([p for p in view["projects"] if int(p.task_total) > 0]) > 0;
    started = len([r for r in view["roles"] if r.agent_on]) > 0;
    items.append(GuideItem(key="name", label="Name the workspace", done=guide.named));
    items.append(
        GuideItem(key="line", label="See how work moves", done=guide.line_seen)
    );
    items.append(GuideItem(key="task", label="Add your first task", done=tasks));
    items.append(
        GuideItem(
            key="github", label="Connect GitHub", done=bool(view["github_connected"])
        ),
    );
    items.append(
        GuideItem(key="repo", label="Link a repository", done=len(view["repos"]) > 0)
    );
    items.append(GuideItem(key="agents", label="Start your agents", done=started));
    if guide.tests_step {
        items.append(
            GuideItem(
                key="tests",
                label="Let " + guide.tests_step + " run tests",
                done=guide.tests_set,
            ),
        );
    }
    items.append(GuideItem(key="run", label="Watch a first run", done=guide.ran));
    return items;
}

impl guideOpen(items: list[GuideItem], view: any) -> bool {
    if len(items) == 0 or view["guide"].hidden {
        return False;
    }
    return len([i for i in items if not i.done]) > 0;
}

impl openGuideItem(key: str, path: str, view: any) {
    w: any = window;
    if key == "name" {
        openSettings("general", "");
    } elif key == "line" {
        navigate("/flowlines");
    } elif key == "task" and path == "/board" {
        w.dispatchEvent(new(w.CustomEvent, "flowline:new-task"));
    } elif key == "task" {
        navigate("/board?new=1");
    } elif key in ["github", "repo"] {
        openSettings("github", "");
    } elif key == "agents" {
        navigate("/ai");
    } elif key == "tests" {
        navigate("/ai?tab=agents&agent=" + str(view["guide"].tests_agent));
    } else {
        navigate("/ai?tab=activity");
    }
}

impl noteGuide(item: str) {
    try {
        result = await (root spawn NoteGuide(item=item));
        rememberGuide(result.reports[0] if result.reports else None);
    } except Exception as e {
        return;
    }
}
