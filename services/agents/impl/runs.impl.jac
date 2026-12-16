impl catalogue_name(key: str) -> str {
    for known in AI_RESPONSIBILITIES {
        if known["key"] == key {
            return known["name"];
        }
    }
    return RUN_NAMES.get(key, key);
}

impl unit_key(r: any) -> str {
    if isinstance(r, Agent) {
        return CODING if agent_implements(r) else "code_review";
    }
    return r.key;
}

impl pr_of(t: Task) -> list[any] {
    link = t.pr_link.strip();
    marker = "github.com/";
    if marker in link and "/pull/" in link {
        rest = link.split(marker, 1)[1];
        parts = rest.split("/");
        if len(parts) >= 4 and parts[2] == "pull" {
            digits = "".join([ch for ch in parts[3] if ch.isdigit()]);
            if digits {
                return [parts[0] + "/" + parts[1], int(digits)];
            }
        }
    }
    if t.pr_number > 0 and t.gh_repo {
        return [t.gh_repo, t.pr_number];
    }
    return [];
}

impl run_repo(holder: Root, t: Task, a: Agent) -> str {
    connected = [r.full_name for r in [holder --> [?:Repo]]];
    if t.gh_repo {
        return t.gh_repo if t.gh_repo in connected else "";
    }
    for p in [t <-- [?:Project]] {
        names = [r.full_name for r in [p ->:HasRepo:-> [?:Repo]]];
        if len(names) == 1 {
            return names[0];
        }
    }
    named = resolve(a.repo_id) if a.repo_id else None;
    return named.full_name if isinstance(named, Repo) and owned(holder, named) else "";
}

impl why_not(holder: Root, t: Task, r: any) -> str {
    if unit_key(r) != CODING {
        return "" if pr_of(t) else "no linked pull request";
    }
    if not sandbox_host() {
        return "this server runs no coding agents";
    }
    return "" if run_repo(holder, t, r) else "no repository";
}

impl queue_responsibilities(
    holder: Root, t: Task, step: WorkflowStep, stamp: str, fresh_commit: bool = False
) -> str {
    wanted: list[any] = [];
    wanted.extend(responsibilities_on_step(holder, step));
    wanted.extend(agents_on_step(holder, step, t.project_id));
    if fresh_commit {
        wanted = [r for r in wanted if unit_key(r) != CODING];
    }
    if not wanted {
        return "";
    }
    if not ai_enabled(holder) {
        names = ", ".join([catalogue_name(unit_key(r)).lower() for r in wanted]);
        return " · AI " + names + " skipped: AI is off";
    }
    box = agent_runs_box(holder);
    day = stamp[:10];
    queued: list[str] = [];
    lanes: list[str] = [];
    fresh: dict[str, str] = {};
    skipped: dict[str, list[str]] = {};
    for r in wanted {
        key = unit_key(r);
        name = catalogue_name(key).lower();
        why = why_not(holder, t, r);
        busy = [a.status for a in active_run(holder, jid(t), jid(r))];
        if not why and ("queued" in busy or (busy and not fresh_commit)) {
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
        coding = key == CODING;
        pr: list[any] = ["", 0] if coding else pr_of(t);
        run = box ++> AgentRun(
            task_id=jid(t),
            responsibility_id=jid(r),
            key=key,
            step_id=jid(step),
            run_key=agent_run_key(jid(t), jid(r), "queued:" + stamp),
            status="queued",
            pr_repo=run_repo(holder, t, r) if coding else str(pr[0]),
            pr_number=int(pr[1]),
            model=r.model,
            queued_at=stamp,
            next_try_at=stamp,
            kind=CODING if coding else "",
            agent=r.runner if coding else "",
        );
        on_attached(holder, run);
        fresh[jid(run)] = "queued";
        box.day_counts = {day: used + 1};
        queued.append(name);
        if run.kind not in lanes {
            lanes.append(run.kind);
        }
    }
    tail = "";
    if queued {
        t.ai_queued_at = stamp;
        settle_ai(holder, t, fresh, stamp);
        for lane in lanes {
            note_queued(jid(holder), stamp, lane);
        }
        tail = " · Queued AI " + ", ".join(queued);
    }
    for why in skipped {
        tail = tail + " · AI " + ", ".join(skipped[why]) + " skipped: " + why;
    }
    return tail;
}
