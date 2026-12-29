impl catalogue_name(key: str) -> str {
    return RUN_NAMES.get(key, key);
}

impl run_repo(holder: Root, t: Task, a: Agent) -> str {
    connected = [r.full_name for r in [holder --> [?:Repo]]];
    if t.gh_repo {
        return t.gh_repo if t.gh_repo in connected else "";
    }
    for p in [t <-- [?:Project]] {
        named = repo_of_project(p);
        if named {
            return named;
        }
    }
    spare = resolve(a.repo_id) if a.repo_id else None;
    return spare.full_name if isinstance(spare, Repo) and owned(holder, spare) else "";
}

impl open_pull_of(t: Task, full_name: str) -> int {
    if t.pr_number > 0
        and full_name
        and t.gh_repo == full_name
        and t.pr_state in OPEN_PULL
    {
        return t.pr_number;
    }
    return 0;
}

impl pull_branch(holder: Root, t: Task, number: int, full_name: str) -> str {
    for r in runs_of_task(holder, jid(t)) {
        came: RunResult = r.result;
        if r.pr_number == number
            and r.pr_repo == full_name
            and came.push == "pushed"
            and came.branch.startswith(BRANCH_PREFIX)
        {
            return came.branch;
        }
    }
    return "";
}

impl follow_up_of(
    holder: Root, t: Task, number: int, full_name: str, step_id: str, a: Agent
) -> int {
    if number <= 0
        or not edits_on(holder, t, step_id, a)
        or not pull_branch(holder, t, number, full_name)
    {
        return 0;
    }
    most = 0;
    for r in runs_of_task(holder, jid(t)) {
        if r.pr_number == number and r.pr_repo == full_name and r.follow_up > most {
            most = r.follow_up;
        }
    }
    return most + 1;
}

impl rounds_used(number: int, used: int) -> str {
    return "PR #"
        + str(number)
        + " has had "
        + str(used)
        + " follow-ups, so a person decides";
}

impl pushed_head(holder: Root, t: Task, number: int, full_name: str) -> str {
    for r in runs_of_task(holder, jid(t)) {
        came: RunResult = r.result;
        if r.pr_number == number
            and r.pr_repo == full_name
            and came.push == "pushed"
            and came.branch.startswith(BRANCH_PREFIX)
        {
            return came.head_sha;
        }
    }
    return "";
}

impl rounds_over(holder: Root, t: Task, onto: WorkflowStep) -> str {
    for a in agents_on_step(holder, onto, t.project_id) {
        repo = run_repo(holder, t, a);
        number = open_pull_of(t, repo);
        follow = follow_up_of(holder, t, number, repo, jid(onto), a) if repo else 0;
        if follow > RUN_LIMITS["rounds"] {
            return rounds_used(number, follow - 1);
        }
    }
    return "";
}

impl after_merge(holder: Root, step_id: str) -> bool {
    for s in steps_of(holder) {
        for tr in s.transitions {
            if str(tr.get("to") or "") == step_id
                and tr.get("trigger", "") == "pr_merged"
            {
                return True;
            }
        }
    }
    return False;
}

impl edit_spent(holder: Root, t: Task, step_id: str, run_id: str) -> bool {
    if not after_merge(holder, step_id) {
        return False;
    }
    if not on_its_own(holder, t) {
        return True;
    }
    for r in runs_of_task(holder, jid(t)) {
        came: RunResult = r.result;
        if jid(r) != run_id and r.step_id == step_id and came.push == "pushed" {
            return True;
        }
    }
    return False;
}

impl edits_on(holder: Root, t: Task, step_id: str, a: Agent, run_id: str = "") -> bool {
    landed = resolve(step_id) if step_id else None;
    if not isinstance(landed, WorkflowStep)
        or not owned(holder, landed)
        or "edit_repo" not in a.tools
    {
        return False;
    }
    for arrow in landed.transitions {
        onto = resolve(str(arrow.get("to") or ""));
        if isinstance(onto, WorkflowStep) and onto.needs_pr and owned(holder, onto) {
            return not edit_spent(holder, t, step_id, run_id);
        }
    }
    return False;
}

impl contents_short(holder: Root) -> bool {
    for c in [holder --> [?:GithubConnection]] {
        if c.installation_id > 0
            and c.status == "ok"
            and c.contents in ["none", "read"]
        {
            return True;
        }
    }
    return False;
}

impl why_not(holder: Root, t: Task, a: Agent, step_id: str) -> str {
    if not sandbox_host() {
        return "this server runs no coding agents";
    }
    trouble = key_trouble(holder, a.model);
    if trouble {
        return trouble;
    }
    if not tokens_left(holder) {
        return "today's tokens are used";
    }
    if run_repo(holder, t, a) {
        return "GitHub has not been given the Contents permission"
            if edits_on(holder, t, step_id, a) and contents_short(holder)
            else "";
    }
    several = [p for p in [t <-- [?:Project]] if len([p ->:HasRepo:-> [?:Repo]]) > 1];
    return "the project has no main repository"
        if several and not t.gh_repo
        else "no repository";
}

impl queue_agents(holder: Root, t: Task, step: WorkflowStep, stamp: str) -> str {
    wanted = agents_on_step(holder, step, t.project_id)
        if agents_started(holder)
        else [];
    if not wanted {
        return "";
    }
    box = agent_runs_box(holder);
    day = stamp[:10];
    queued: list[str] = [];
    fresh: dict[str, str] = {};
    skipped: dict[str, list[str]] = {};
    for a in wanted {
        name = catalogue_name(CODING).lower();
        why = why_not(holder, t, a, jid(step));
        if not why and active_run(holder, jid(t), jid(a)) {
            continue;
        }
        used = int(box.day_counts.get(day, 0));
        if not why and used >= AGENT_LIMITS["daily_runs"] {
            why = "daily AI budget reached";
        }
        repo = run_repo(holder, t, a) if not why else "";
        number = open_pull_of(t, repo);
        follow = follow_up_of(holder, t, number, repo, jid(step), a) if repo else 0;
        if follow > RUN_LIMITS["rounds"] {
            why = rounds_used(number, follow - 1);
        }
        if why {
            skipped[why] = skipped.get(why, []) + [name];
            continue;
        }
        run = box ++> AgentRun(
            task_id=jid(t),
            responsibility_id=jid(a),
            key=CODING,
            step_id=jid(step),
            run_key=agent_run_key(jid(t), jid(a), "queued:" + stamp),
            status="queued",
            pr_repo=repo,
            pr_number=number,
            follow_up=follow,
            model=a.model,
            queued_at=stamp,
            next_try_at=stamp,
            kind=CODING,
            agent=a.runner,
        );
        on_attached(holder, run);
        fresh[jid(run)] = "queued";
        box.day_counts = {day: used + 1};
        queued.append(name);
    }
    tail = "";
    if queued {
        t.ai_queued_at = stamp;
        settle_ai(holder, t, fresh, stamp);
        note_queued(jid(holder), stamp, CODING);
        tail = " · Queued AI " + ", ".join(queued);
    }
    for why in skipped {
        tail = tail + " · AI " + ", ".join(skipped[why]) + " skipped: " + why;
    }
    return tail;
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.agents");
}
