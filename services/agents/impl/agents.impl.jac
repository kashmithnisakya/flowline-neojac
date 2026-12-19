impl refusal(error: str, message: str) -> dict[str, any] {
    return {"ok": False, "error": error, "message": message};
}

impl read_ai(holder: Root) -> AiSettings {
    enabled = False;
    enabled_at = "";
    for box in [holder --> [?:AgentRuns]] {
        if box.enabled {
            enabled = True;
            enabled_at = box.enabled_at;
        }
    }
    return AiSettings(enabled=enabled, enabled_at=enabled_at);
}

impl GetAiSettings.start with Root entry {
    report read_ai(here);
}

impl SetAiEnabled.start with Root entry {
    visit agent_runs_box(here);
}

impl SetAiEnabled.turn with AgentRuns entry {
    if self.enabled and not here.enabled {
        here.enabled_at = now_iso();
    }
    here.enabled = self.enabled;
    report {"ok": True, "enabled": here.enabled, "enabled_at": here.enabled_at};
}

impl ListRuns.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report [];
    }
}

impl ListRuns.gather with AgentRuns entry {
    runs = [here --> [?:AgentRun, task_id == self.task_id]] if self.task_id else [];
    runs.sort(key=lambda (r: AgentRun) { jid(r) }, reverse=True);
    runs.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    report [agent_run_view(r) for r in runs];
}

impl attention_runs(box: AgentRuns) -> list[AgentRun] {
    since = shift_day(today_iso(), -ATTENTION_DAYS);
    out = list([box --> [?:AgentRun, status == "failed", queued_at >= since]]);
    out.extend([box --> [?:AgentRun, verdict == "request_changes", queued_at >= since]]);
    out.sort(key=lambda (r: AgentRun) { jid(r) }, reverse=True);
    out.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    return out;
}

impl ListAgentRuns.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report AgentRunPage(rows=[], daily_limit=AGENT_LIMITS["daily_runs"]);
    }
}

impl ListAgentRuns.gather with AgentRuns entry {
    (_, size, start, stop) = page_bounds(self.page, self.page_size, RUNS_PAGE, RUNS_PAGE_MAX);
    found: list[AgentRun] = attention_runs(here) if self.attention else [here --> [?:AgentRun]];
    if not self.attention {
        found.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    }
    found = found[start:stop + 1];
    names: dict[str, str] = {};
    for p in projects_of(root) {
        names[jid(p)] = p.name;
    }
    rows: list[AgentRunLine] = [];
    for r in found[:size] {
        t = resolve(r.task_id);
        known = isinstance(t, Task);
        rows.append(
            AgentRunLine(
                **vars(agent_run_view(r)),
                task_title=t.title if known else "",
                project_name=names.get(t.project_id, "") if known else "",
            ),
        );
    }
    report AgentRunPage(
        rows=rows,
        has_more=len(found) > size,
        runs_today=int(here.day_counts.get(now_iso()[:10], 0)),
        daily_limit=AGENT_LIMITS["daily_runs"],
    );
}

impl find_run.locate with Root entry {
    target = resolve(self.run_id);
    if isinstance(target, AgentRun) and owned(here, target) {
        chosen: AgentRun = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown run.");
    }
}

impl settle_run_task(holder: Root, run: AgentRun, stamp: str) {
    t = resolve(run.task_id);
    if isinstance(t, Task) and owned(holder, t) {
        settle_ai(holder, t, {jid(run): run.status}, stamp);
    }
}

impl RetryRun.retry with AgentRun entry {
    if here.status not in ["failed", "skipped", "cancelled"] {
        report refusal("not_retryable", "Only a failed, skipped or cancelled run can run again.");
        disengage;
    }
    if here.kind != CODING {
        report refusal("not_retryable", "Reviews no longer run, so this one cannot run again.");
        disengage;
    }
    if not ai_enabled(root) {
        report refusal("ai_off", "AI is turned off for this workspace.");
        disengage;
    }
    stamp = now_iso();
    here.status = "queued";
    here.error = "";
    here.queued_at = stamp;
    here.next_try_at = stamp;
    here.lease_until = "";
    here.tries_from = here.attempts;
    here.cancel = False;
    here.result = RunResult();
    here.started_at = "";
    here.finished_at = "";
    settle_run_task(root, here, stamp);
    note_queued(jid(root), stamp, here.kind);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}

impl CancelRun.cancel with AgentRun entry {
    if here.status not in ["queued", "running"] {
        report refusal("not_cancellable", "Only a queued or running run can be cancelled.");
        disengage;
    }
    if here.kind == CODING and here.status == "running" {
        here.cancel = True;
        report {"ok": True, "run": encode(agent_run_view(here))};
        disengage;
    }
    stamp = now_iso();
    here.status = "cancelled";
    here.error = "Cancelled.";
    here.lease_until = "";
    here.finished_at = stamp;
    settle_run_task(root, here, stamp);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}
