impl turned_away(status: int, why: str, headers: dict[str, str] = {}) -> Response {
    return reply(status, {"ok": False, "error": why}, headers);
}

impl counted(raw: any) -> bool {
    return (isinstance(raw, int) or isinstance(raw, float))
        and not isinstance(raw, bool)
        and 0 <= raw < 1000000000000;
}

impl keep_usage(run: AgentRun, usage: any) {
    if not isinstance(usage, dict) {
        return;
    }
    cost = usage.get("cost");
    if isinstance(cost, dict) and cost.get("currency") == "USD" and counted(cost.get("amount")) {
        spent = float(cost["amount"]);
        if spent != run.cost_usd {
            run.cost_usd = spent;
        }
    }
    if counted(usage.get("tokens_in")) {
        run.tokens_in = int(usage["tokens_in"]);
    }
    if counted(usage.get("tokens_out")) {
        run.tokens_out = int(usage["tokens_out"]);
    }
}

impl renew_lease(run: AgentRun) {
    whole = RUN_LIMITS["lease_seconds"];
    left = -60.0 * minutes_since(run.lease_until);
    if left < whole / 2 {
        run.lease_until = stamp_after(whole);
    }
}

impl with_run(asked: Request, act: Callable[[AgentRun, dict[str, any]], Response]) -> Response {
    if len(asked.body) > MAX_BODY_BYTES {
        return turned_away(413, "too_large");
    }
    row = read_run_token(bearer_of(asked.headers.get("authorization", "")), "bridge");
    holder = workspace_root(row.root_jid) if row is not None else None;
    if row is None or holder is None {
        return turned_away(401, "bad_token", {"WWW-Authenticate": "Bearer realm=\"flowline\""});
    }
    held = consume_limit("agent-runs", jid(row), RUN_CALLS_PER_MINUTE, 60);
    if held > 0 {
        return turned_away(429, "too_many", {"Retry-After": str(held)});
    }
    said: any = None;
    try {
        said = json.loads(asked.body.decode());
    } except Exception {
        return turned_away(400, "bad_body");
    }
    if not isinstance(said, dict) {
        return turned_away(400, "bad_body");
    }
    run = resolve(row.run_jid);
    if not isinstance(run, AgentRun)
        or not owned(holder, run)
        or run.status not in OPEN_RUN
        or said.get("attempt") != run.attempts
    {
        return turned_away(409, "stale");
    }
    return act(run, said);
}

impl take_sync(run: AgentRun, said: dict[str, any]) -> Response {
    sent = said.get("events", []);
    if not good_events(sent) {
        return turned_away(400, "bad_events");
    }
    store_events(run, sent);
    keep_usage(run, said.get("usage"));
    renew_lease(run);
    return reply(200, {"ok": True, "stored": run.seq, "cancel": run.cancel, "answer": None});
}

impl take_result(run: AgentRun, said: dict[str, any]) -> Response {
    stop = sent_text(said, "stop", RESULT_TEXT["stop"]);
    if not stop {
        return turned_away(400, "bad_result");
    }
    if not run.result.stop {
        files = said.get("files");
        run.result = RunResult(
            stop=stop,
            changed=said.get("changed") == True,
            branch=sent_text(said, "branch", RESULT_TEXT["branch"]),
            head_sha=sent_text(said, "head_sha", RESULT_TEXT["head_sha"]),
            files=int(files) if counted(files) else 0,
            summary=sent_text(said, "summary", RESULT_TEXT["summary"]),
            error=sent_text(said, "error", RESULT_TEXT["error"]),
        );
        keep_usage(run, said.get("usage"));
    }
    return reply(200, {"ok": True});
}

impl run_sync(asked: Request) -> Response {
    return with_run(asked, take_sync);
}

impl run_result(asked: Request) -> Response {
    return with_run(asked, take_result);
}
