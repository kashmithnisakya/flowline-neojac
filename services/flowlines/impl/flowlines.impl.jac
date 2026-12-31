impl flow_pool(holder: Root, project_id: str, done_days: int) -> list[Task] {
    cutoff = done_cutoff(done_days);
    if not project_id {
        first = default_project(holder);
        return project_working(first, cutoff) if first is not None else [];
    }
    p = resolve(project_id);
    if not isinstance(p, Project) or not owned(holder, p) {
        return [];
    }
    return project_working(p, cutoff);
}

impl landing_step(t: Task, known: list[str], first_of_kind: dict[str, str]) -> str {
    if t.step_id and t.step_id in known {
        return t.step_id;
    }
    kind = STATUS_KIND[t.status] if t.status in STATUS_KIND else "active";
    if kind in first_of_kind {
        return str(first_of_kind[kind]);
    }
    return "";
}

impl transition(
    to: str,
    label: str,
    carries: str,
    trigger: str,
    github: str,
    keep: bool,
    verdict: str = "",
) -> dict[str, str] {
    fired = trigger.strip() if trigger.strip() in TRANSITION_TRIGGERS else "";
    named = github.strip()[:50];
    return {
        "to": to,
        "label": label.strip(),
        "carries": carries.strip() if carries.strip() in CARRY_KINDS else "",
        "trigger": fired,
        "github_label": named,
        "keep_label": "yes" if keep and named else "",
        "verdict": verdict.strip()[:30],
    };
}

impl read_flow_line_meta(box: WorkflowSteps) -> dict[str, str] {
    return {"name": box.name, "template_key": box.template_key};
}

impl GetFlowLineMeta.start with Root entry {
    visit [here --> [?:WorkflowSteps]] else {
        report {"name": "Flow line", "template_key": ""};
    }
}

impl GetFlowLineMeta.read with WorkflowSteps entry {
    report read_flow_line_meta(here);
}

impl read_flow_line(
    box: WorkflowSteps, holder: Root, project_id: str, with_counts: bool, done_days: int
) -> list[StepView] {
    ensure_arrows(holder);
    views: list[StepView] = [];
    line_steps = [box --> [?:WorkflowStep]];
    ai_on = agents_started(holder);
    for st in line_steps {
        view = step_view(st, line_steps);
        if ai_on {
            view.ai = [a.name for a in agents_on_step(holder, st, "")];
        }
        views.append(view);
    }
    views.sort(key=lambda (s: StepView) { s.sort_order });
    if not with_counts {
        return views;
    }
    ensure_tallies(holder);
    counts: dict[str, int] = {};
    titles: dict[str, list[str]] = {};
    known: list[str] = [];
    first_of_kind: dict[str, str] = {};
    for v in views {
        counts[v.id] = 0;
        titles[v.id] = [];
        known.append(v.id);
        if v.kind not in first_of_kind {
            first_of_kind[v.kind] = v.id;
        }
    }
    pool = flow_pool(holder, project_id, done_days);
    pool.sort(key=lambda (t: Task) { jid(t) });
    pool.sort(key=lambda (t: Task) { t.sort_order });
    for t in pool {
        landing = landing_step(t, known, first_of_kind);
        if landing {
            counts[landing] = int(counts[landing]) + 1;
            held = titles[landing];
            if len(held) < STEP_TITLES {
                held.append(t.title);
            }
        }
    }
    for v in views {
        v.task_count = counts[v.id];
        v.task_titles = titles[v.id];
    }
    return views;
}

impl GetFlowLine.start with Root entry {
    visit [here --> [?:WorkflowSteps]] else {
        report [];
    }
}

impl GetFlowLine.gather with WorkflowSteps entry {
    report read_flow_line(
        here, home_of(here), self.project_id, self.with_counts, self.done_days
    );
}

impl ListStepTasks.start with Root entry {
    ensure_tallies(here);
    target = resolve(self.step_id);
    if isinstance(target, WorkflowStep) and owned(here, target) {
        chosen: WorkflowStep = target;
        visit [chosen];
    } else {
        (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
        report TaskPage(rows=[], page=p, page_size=size, has_more=False, total=0);
    }
}

impl ListStepTasks.gather with WorkflowStep entry {
    (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
    wanted = jid(here);
    known: list[str] = [];
    first_of_kind: dict[str, str] = {};
    for st in steps_of(root) {
        known.append(jid(st));
        if st.kind not in first_of_kind {
            first_of_kind[st.kind] = jid(st);
        }
    }
    picked: list[Task] = [];
    for t in flow_pool(root, self.project_id, self.done_days) {
        if landing_step(t, known, first_of_kind) != wanted {
            continue;
        }
        picked.append(t);
    }
    picked.sort(key=lambda (t: Task) { jid(t) });
    picked.sort(key=lambda (t: Task) { t.sort_order });
    report TaskPage(
        rows=hydrate_rows(root, picked[start:end]),
        page=p,
        page_size=size,
        has_more=len(picked) > end,
        total=len(picked),
    );
    disengage;
}

impl SeedWorkspace.start with Root entry {
    visit steps_box(here);
}

impl SeedWorkspace.seed with WorkflowSteps entry {
    existing = [here --> [?:WorkflowStep]];
    if existing {
        views: list[StepView] = [];
        for s in existing {
            views.append(step_view(s, existing));
        }
        views.sort(key=lambda (v: StepView) { v.sort_order });
        report views;
        disengage;
    }
    chosen: dict[str, any] = {};
    for t in FLOW_LINE_TEMPLATES {
        if t["key"] == SETUP_TEMPLATE {
            chosen = t;
        }
    }
    if not chosen {
        report [];
        disengage;
    }
    spelled: dict[str, str] = {};
    seeded_roles: list[Role] = [];
    if "roles" in chosen {
        raw_roles: list[dict[str, str]] = chosen["roles"];
        rbox = roles_box(root);
        held = [rbox --> [?:Role]];
        r_order = 1024.0;
        for rr in raw_roles {
            role = role_named(held, rr["name"]);
            if not role {
                role = rbox ++> Role(
                    name=rr["name"],
                    blurb=rr["blurb"] if "blurb" in rr else "",
                    color=rr["color"] if "color" in rr else "",
                    sort_order=r_order,
                );
                on_attached(root, role);
                held.append(role);
            }
            spelled[rr["name"]] = role.name;
            r_order = r_order + 1024.0;
        }
        seeded_roles = held;
    }
    stamp = now_iso();
    made: list[WorkflowStep] = [];
    order = 1024.0;
    raw_steps: list[dict[str, any]] = chosen["steps"];
    for spec in raw_steps {
        kind = spec["kind"] if spec["kind"] in STEP_KINDS else "active";
        owner = str(spec["owner"]) if "owner" in spec else "";
        fresh = here ++> WorkflowStep(
            name=spec["name"],
            kind=kind,
            color=spec["color"],
            owner=spelled.get(owner, owner),
            blurb=str(spec["blurb"]) if "blurb" in spec else "",
            needs_due_date=bool(spec["needs_due_date"])
                if "needs_due_date" in spec
                else False,
            needs_pr=bool(spec["needs_pr"]) if "needs_pr" in spec else False,
            x=spec["x"],
            y=spec["y"],
            sort_order=order,
            created_at=stamp,
            updated_at=stamp,
        );
        on_attached(root, fresh);
        made.append(fresh);
        order = order + 1024.0;
    }
    wording: list[str] = [];
    if "link_labels" in chosen {
        wording = chosen["link_labels"];
    }
    cargo: list[str] = [];
    if "link_carries" in chosen {
        cargo = chosen["link_carries"];
    }
    fires: list[str] = [];
    if "link_triggers" in chosen {
        fires = chosen["link_triggers"];
    }
    matches: list[str] = [];
    if "link_github_labels" in chosen {
        matches = chosen["link_github_labels"];
    }
    keeps: list[bool] = [];
    if "link_keep_labels" in chosen {
        keeps = chosen["link_keep_labels"];
    }
    verdicts: list[str] = [];
    if "link_verdicts" in chosen {
        verdicts = chosen["link_verdicts"];
    }
    raw_links: list[list[int]] = chosen["links"];
    for (i, pair) in enumerate(raw_links) {
        source = made[pair[0]];
        target = made[pair[1]];
        source.transitions = source.transitions + [
            transition(
                jid(target),
                wording[i] if i < len(wording) else "",
                cargo[i] if i < len(cargo) else "",
                fires[i] if i < len(fires) else "",
                matches[i] if i < len(matches) else "",
                keeps[i] if i < len(keeps) else False,
                verdicts[i] if i < len(verdicts) else "",
            ),
        ];
    }
    here.template_key = SETUP_TEMPLATE;
    here.verdicts_at = stamp;
    here.links_at = stamp;
    role_agents(root, seeded_roles, made);
    views: list[StepView] = [];
    for m in made {
        views.append(step_view(m, made));
    }
    report views;
}
