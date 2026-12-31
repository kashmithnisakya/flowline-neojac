impl readyItems(
    view: any, keys: AiKeys | None, runner: str, projectId: str = ""
) -> list[ReadyItem] {
    items: list[ReadyItem] = [];
    if not view or not view["ok"] {
        return items;
    }
    gh: any = view["github"];
    held = keyOf(keys, runner);
    maker = str(makerOf(runner)["name"]);
    keyed = held is not None and not held.refused_at;
    items.append(
        ReadyItem(
            key="key",
            label="A key to run on",
            done=keyed,
            value=maker if keyed else "",
            note=(maker + " refused this key.")
                if held is not None and not keyed
                else "",
            act="Replace key" if held is not None else "Add key",
        ),
    );
    home = bool(gh.sandbox_ready) if gh else False;
    place = ReadyItem(
        key="host",
        label="A place for runs",
        done=home,
        value="Sandbox host" if home else "",
        note="" if home else "Whoever runs this server sets one up.",
    );
    linked = bool(view["github_connected"]);
    if projectId {
        mine = [r for r in view["repos"] if r.project_id == projectId];
        owner = [p for p in view["projects"] if jid(p) == projectId];
        mainId = str(owner[0].main_repo) if len(owner) > 0 else "";
        cloned = mine if len(mine) == 1 else [r for r in mine if r.id == mainId];
        shown = cloned[0].full_name.split("/")[-1] if len(cloned) > 0 else "";
        items.append(
            ReadyItem(
                key="repo",
                label="A repository to clone",
                done=len(cloned) > 0,
                value=shown,
                note="Make one of them main."
                    if len(mine) > 1 and len(cloned) == 0
                    else "",
                act="Link" if len(mine) == 0 else "",
            ),
        );
        writes = linked and str(gh.contents) not in ["none", "read"];
        items.append(
            ReadyItem(
                key="pulls",
                label="GitHub can take a pull request",
                done=writes,
                value="Contents: write" if writes else "",
                note="" if writes or not linked else "The App may not change code yet.",
                act="Connect" if not linked else "See why",
            ),
        );
        items.append(place);
    } else {
        items.append(place);
        items.append(
            ReadyItem(
                key="github",
                label="GitHub connected",
                done=linked,
                value=("@" + str(gh.account_login))
                    if linked and gh.account_login
                    else "",
                act="Connect",
            ),
        );
        active = [p for p in view["projects"] if p.active];
        with_repo = [
            p
            for p in active
            if len([r for r in view["repos"] if r.project_id == jid(p)]) > 0
        ];
        items.append(
            ReadyItem(
                key="repos",
                label="Each project has a repository",
                done=len(active) > 0 and len(with_repo) == len(active),
                value=str(len(with_repo)) + " of " + str(len(active)),
                act="Link",
            ),
        );
    }
    guide: any = view["guide"];
    if guide and guide.tests_step {
        items.append(
            ReadyItem(
                key="tests",
                label="A test command for " + str(guide.tests_step),
                done=bool(guide.tests_set),
                note="" if guide.tests_set else "Without one, no run tests its change.",
                act="Add",
            ),
        );
    }
    return items;
}

impl openAgentKey(provider: str) {
    w: any = window;
    if str(w.location.pathname) == "/ai" {
        w.dispatchEvent(
            new(w.CustomEvent, AGENT_KEY_EVENT, {"detail": {"provider": provider}})
        );
        return;
    }
    navigate("/ai?tab=settings&key=" + provider);
}

impl openReady(key: str, view: any, runner: str) {
    if key == "key" {
        openAgentKey(str(makerOf(runner)["key"]));
    } elif key in ["github", "pulls"] {
        openSettings("github", "");
    } elif key == "repos" {
        bare = [
            p
            for p in view["projects"]
            if p.active
                and len([r for r in view["repos"] if r.project_id == jid(p)]) == 0
        ];
        if len(bare) > 0 {
            navigate("/project?id=" + jid(bare[0]));
        }
    } elif key == "tests" {
        navigate("/ai?tab=agents&agent=" + str(view["guide"].tests_agent));
    }
}
