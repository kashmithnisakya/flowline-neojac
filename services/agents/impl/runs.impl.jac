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

impl why_not(holder: Root, t: Task, a: Agent) -> str {
    if not sandbox_host() {
        return "this server runs no coding agents";
    }
    refused = key_refused(holder, a.model);
    if refused {
        return refused;
    }
    if not tokens_left(holder) {
        return "today's tokens are used";
    }
    if run_repo(holder, t, a) {
        return "";
    }
    several = [p for p in [t <-- [?:Project]] if len([p ->:HasRepo:-> [?:Repo]]) > 1];
    return "the project has no main repository" if several and not t.gh_repo else "no repository";
}

impl queue_agents(holder: Root, t: Task, step: WorkflowStep, stamp: str) -> str {
    wanted = agents_on_step(holder, step, t.project_id) if agents_started(holder) else [];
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
        why = why_not(holder, t, a);
        if not why and active_run(holder, jid(t), jid(a)) {
            continue;
        }
        used = int(box.day_counts.get(day, 0));
        if not why and used >= AGENT_LIMITS["daily_runs"] {
            why = "daily AI budget reached";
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
            pr_repo=run_repo(holder, t, a),
            pr_number=0,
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
