impl workspace_view(holder: Root) -> WorkspaceView {
    projects = projects_of(holder);
    projects.sort(key=lambda (pr: Project) { pr.name });
    steps: list[StepView] = [];
    line_steps = steps_of(holder);
    ai_on = agents_started(holder);
    for st in line_steps {
        view = step_view(st, line_steps);
        if ai_on {
            view.ai = [a.name for a in agents_on_step(holder, st, "")];
        }
        steps.append(view);
    }
    steps.sort(key=lambda (s: StepView) { s.sort_order });
    repos: list[RepoView] = [];
    for r in [holder --> [?:Repo]] {
        repos.append(repo_view(r));
    }
    repos.sort(key=lambda (rv: RepoView) { rv.full_name });
    roles: list[RoleView] = [];
    for ro in roles_of(holder) {
        roles.append(role_view(ro));
    }
    roles.sort(key=lambda (rl: RoleView) { rl.sort_order });
    for abox in [holder --> [?:Agents]] {
        for a in [abox --> [?:Agent, for_role == True]] {
            for rv in roles {
                if rv.id == a.role_id {
                    rv.agent_id = jid(a);
                    rv.agent_on = ai_on;
                }
            }
        }
    }
    filter_sets: list[FilterSetView] = [
        filter_set_view(fs)
        for fs in filter_sets_of(holder)
    ];
    filter_sets.sort(key=lambda (fv: FilterSetView) { fv.id });
    filter_sets.sort(key=lambda (fv: FilterSetView) { fv.name.lower() });
    flow_name = "Flow line";
    template_key = "";
    for box in [holder --> [?:WorkflowSteps]] {
        flow_name = box.name;
        template_key = box.template_key;
    }
    c = connection_of(holder);
    ensure_bound(holder, c);
    github = connection_view(c);
    return WorkspaceView(
        projects=projects,
        steps=steps,
        repos=repos,
        roles=roles,
        filter_sets=filter_sets,
        github_connected=github.connected,
        flow_name=flow_name,
        template_key=template_key,
        github=github,
        webhook_live=github.connected
            and minutes_since(github.webhook_seen_at) < LIVE_WINDOW_MINUTES,
        guide=guide_view(holder, steps),
        ai_open=open_run_count(holder),
        chat_needs_key=bool(sandbox_host()) and not has_key(holder, ROLE_AGENT_MODEL),
    );
}

impl guide_view(holder: Root, steps: list[StepView]) -> GuideView {
    org = organization_of(holder);
    view = GuideView();
    if org is not None {
        view.hidden = org.guide_hidden;
        view.line_seen = "line" in org.guide_seen;
        view.named = bool(org.name.strip());
    }
    gated = [s.id for s in steps if s.needs_pr];
    merged: list[str] = [];
    for s in steps {
        for (i, to) in enumerate(s.next_ids) {
            if i < len(s.next_triggers) and s.next_triggers[i] == "pr_merged" {
                merged.append(to);
            }
        }
    }
    for abox in [holder --> [?:Agents]] {
        for a in [abox --> [?:Agent, for_role == True]] {
            if "edit_repo" not in a.tools or view.tests_step {
                continue;
            }
            for s in steps {
                opens = len([to for to in s.next_ids if to in gated]) > 0;
                if s.id in a.steps
                    and opens
                    and s.id not in merged
                    and not view.tests_step
                {
                    view.tests_step = s.name;
                    view.tests_agent = jid(a);
                    view.tests_set = len(a.commands) > 0;
                }
            }
        }
    }
    for rbox in [holder --> [?:AgentRuns]] {
        if len([rbox --> [?:AgentRun, kind != ""]]) > 0 {
            view.ran = True;
        }
    }
    return view;
}

impl read_workspace(holder: Root) -> WorkspaceView {
    ensure_tallies(holder);
    ensure_arrows(holder);
    return workspace_view(holder);
}

impl GetWorkspace.gather with Root entry {
    report read_workspace(here);
}

impl organization_of(holder: Root) -> Organization | None {
    found = [holder --> [?:Organization]];
    return found[0] if found else None;
}

impl GetOrganization.read with Root entry {
    kept = organization_of(here);
    report OrganizationView(name=kept.name if kept is not None else "");
}

impl SaveOrganization.keep with Root entry {
    said = self.name.strip()[:ORG_NAME_MAX];
    kept = organization_of(here);
    if kept is None {
        made = Organization(name=said);
        here ++> made;
    } else {
        kept.name = said;
    }
    report OrganizationView(name=said);
}

impl NoteGuide.note with Root entry {
    kept = organization_of(here);
    if kept is None {
        kept = Organization(name="");
        here ++> kept;
    }
    if self.item == "hide" {
        kept.guide_hidden = True;
    } elif self.item == "show" {
        kept.guide_hidden = False;
    } elif self.item in GUIDE_NOTES and self.item not in kept.guide_seen {
        kept.guide_seen = kept.guide_seen + [self.item];
    }
    report guide_view(here, [step_view(st, steps_of(here)) for st in steps_of(here)]);
}
