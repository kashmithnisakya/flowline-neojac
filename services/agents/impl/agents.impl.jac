impl refusal(error: str, message: str) -> dict[str, any] {
    return {"ok": False, "error": error, "message": message};
}

impl read_ai(holder: Root) -> AiSettings {
    held = False;
    for box in [holder --> [?:AgentRuns]] {
        held = box.paused;
    }
    if not agents_started(holder) {
        return AiSettings(
            enabled=False, enabled_at="", runner=main_runner(holder), paused=held
        );
    }
    at = "";
    news: list[str] = [];
    for box in [holder --> [?:AgentRuns]] {
        at = box.enabled_at;
        news = [] if box.told_always_on else came_on(holder);
    }
    return AiSettings(
        enabled=True,
        enabled_at=at,
        came_on=news,
        runner=main_runner(holder),
        paused=held,
    );
}

impl came_on(holder: Root) -> list[str] {
    order: dict[str, float] = {};
    for r in roles_of(holder) {
        order[jid(r)] = r.sort_order;
    }
    off: list[Agent] = [];
    for box in [holder --> [?:Agents]] {
        off.extend([a for a in [box --> [?:Agent]] if a.for_role and not a.enabled]);
    }
    off.sort(key=lambda (a: Agent) { order.get(a.role_id, 0.0) });
    return [a.name for a in off];
}

impl GetAiSettings.start with Root entry {
    report read_ai(here);
}

impl PauseAgents.start with Root entry {
    visit agent_runs_box(here);
}

impl PauseAgents.hold with AgentRuns entry {
    if here.paused != self.paused {
        here.paused = self.paused;
        here.paused_at = now_iso() if self.paused else "";
    }
    report read_ai(root);
}

impl SeenAlwaysOn.start with Root entry {
    visit agent_runs_box(here);
}

impl SeenAlwaysOn.note with AgentRuns entry {
    here.told_always_on = True;
    report {"ok": True};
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
    out.extend(
        [box --> [?:AgentRun, verdict == "request_changes", queued_at >= since]]
    );
    out.extend([box --> [?:AgentRun, status == "waiting"]]);
    out.sort(key=lambda (r: AgentRun) { jid(r) }, reverse=True);
    out.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    out.sort(key=lambda (r: AgentRun) { r.status != "waiting" });
    return out;
}

impl ListAgentRuns.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report AgentRunPage(rows=[], daily_limit=AGENT_LIMITS["daily_runs"]);
    }
}

impl ListAgentRuns.gather with AgentRuns entry {
    (_, size, start, stop) = page_bounds(
        self.page, self.page_size, RUNS_PAGE, RUNS_PAGE_MAX
    );
    found: list[AgentRun] = attention_runs(here)
        if self.attention
        else [here --> [?:AgentRun]];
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
        report refusal(
            "not_retryable", "Only a failed, skipped or cancelled run can run again."
        );
        disengage;
    }
    if here.kind != CODING {
        report refusal(
            "not_retryable", "Reviews no longer run, so this one cannot run again."
        );
        disengage;
    }
    if not agents_started(root) {
        report refusal(
            "stopped", "Your agents are stopped. Start them on the Agents page first."
        );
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
    here.ask = RunAsk();
    here.ask_until = "";
    here.waited = 0;
    here.started_at = "";
    here.finished_at = "";
    settle_run_task(root, here, stamp);
    note_queued(jid(root), stamp, here.kind);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}

impl CancelRun.cancel with AgentRun entry {
    if here.status not in ["queued", "running", "waiting"] {
        report refusal(
            "not_cancellable", "Only a queued or running run can be cancelled."
        );
        disengage;
    }
    if here.kind == CODING and here.status in ["running", "waiting"] {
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

impl with_answer(asked: RunAsk, option: str) -> RunAsk {
    return RunAsk(
        ref=asked.ref,
        tool=asked.tool,
        title=asked.title,
        body=asked.body,
        options=asked.options,
        answer=option,
        asked_at=asked.asked_at,
    );
}

impl AnswerPermission.answer with AgentRun entry {
    asked: RunAsk = here.ask;
    if here.kind != CODING or here.status != "waiting" or not asked.ref {
        report refusal("not_waiting", "This run is not waiting for an answer.");
        disengage;
    }
    if self.ref != asked.ref {
        report refusal("other_ask", "The agent has asked something else since.");
        disengage;
    }
    if asked.answer {
        report refusal("answered", "Someone already answered.");
        disengage;
    }
    if here.ask_until < now_iso() {
        report refusal("late", "The time to answer has passed.");
        disengage;
    }
    if self.option not in [o.id for o in asked.options] {
        report refusal("bad_option", "The agent did not offer that answer.");
        disengage;
    }
    here.ask = with_answer(asked, self.option);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}
