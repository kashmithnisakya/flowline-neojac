impl turned_away(status: int, why: str, headers: dict[str, str] = {}) -> Response {
    return reply(status, {"ok": False, "error": why}, headers);
}

impl counted(raw: any) -> bool {
    return (isinstance(raw, int) or isinstance(raw, float))
        and not isinstance(raw, bool)
        and 0 <= raw < 1000000000000;
}

impl keep_usage(run: AgentRun | ChatSession, usage: any) {
    if not isinstance(usage, dict) {
        return;
    }
    cost = usage.get("cost");
    if isinstance(cost, dict)
        and cost.get("currency") == "USD"
        and counted(cost.get("amount"))
    {
        spent = float(cost["amount"]);
        if spent != run.cost_usd {
            run.cost_usd = spent;
        }
    }
    if counted(usage.get("tokens_in")) and int(usage["tokens_in"]) != run.tokens_in {
        run.tokens_in = int(usage["tokens_in"]);
    }
    if counted(usage.get("tokens_out")) and int(usage["tokens_out"]) != run.tokens_out {
        run.tokens_out = int(usage["tokens_out"]);
    }
}

impl keep_steps(run: AgentRun, usage: any) {
    if isinstance(usage, dict)
        and counted(usage.get("steps"))
        and int(usage["steps"]) != run.steps
    {
        run.steps = int(usage["steps"]);
    }
}

impl note_limit(run: AgentRun) {
    passed = passed_limit(run);
    if passed and not run.limit_passed {
        run.limit_passed = passed;
        run.limit_passed_at = stamp_after(0);
    }
}

impl renew_lease(run: AgentRun | ChatSession) {
    left = -60.0 * minutes_since(run.lease_until);
    if left < LEASE / 2 {
        run.lease_until = stamp_after(LEASE);
    }
}

impl with_run(
    asked: Request,
    act: Callable[[AgentRun, dict[str, any]], Response],
    act_chat: Callable[[ChatSession, dict[str, any]], Response],
) -> Response {
    if len(asked.body) > MAX_BODY_BYTES {
        return turned_away(413, "too_large");
    }
    row = read_run_token(bearer_of(asked.headers.get("authorization", "")), "bridge");
    holder = workspace_root(row.root_jid) if row is not None else None;
    if row is None or holder is None {
        return turned_away(
            401, "bad_token", {"WWW-Authenticate": "Bearer realm=\"flowline\""}
        );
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
    run = open_run(holder, row.run_jid);
    if run is not None {
        if said.get("attempt") != run.attempts {
            return turned_away(409, "stale");
        }
        return act(run, said);
    }
    chat = open_chat(holder, row.run_jid);
    if chat is None or said.get("attempt") != chat.attempts {
        return turned_away(409, "stale");
    }
    return act_chat(chat, said);
}

impl good_ask(given: any) -> bool {
    if not isinstance(given, dict) or not sent_text(given, "ref", 1) {
        return False;
    }
    options = given.get("options");
    if not isinstance(options, list) or not 0 < len(options) <= ASK_OPTIONS {
        return False;
    }
    seen: list[str] = [];
    for o in options {
        if not isinstance(o, dict)
            or not sent_text(o, "id", 1)
            or o.get("kind") not in ASK_KINDS
        {
            return False;
        }
        seen.append(str(o["id"]));
    }
    return len(set(seen)) == len(seen);
}

impl made_ask(given: dict[str, any], now: str) -> RunAsk {
    return RunAsk(
        ref=sent_text(given, "ref", EVENT_TEXT["ref"]),
        tool=sent_text(given, "tool", EVENT_TEXT["tool"]),
        title=sent_text(given, "title", EVENT_TEXT["title"]),
        body=sent_text(given, "body", RUN_LIMITS["diff_bytes"]),
        options=[
            AskOption(
                id=sent_text(o, "id", ASK_WORDS),
                name=sent_text(o, "name", ASK_WORDS),
                kind=str(o["kind"]),
            )
            for o in given["options"]
        ],
        asked_at=now,
    );
}

impl close_ask(run: AgentRun) {
    if run.ask.asked_at {
        run.waited = run.waited + int(max(0.0, minutes_since(run.ask.asked_at) * 60));
    }
    run.ask = RunAsk();
    run.ask_until = "";
}

impl keep_ask(run: AgentRun, given: any) -> bool {
    if given is None {
        if not run.ask.ref {
            return False;
        }
        close_ask(run);
        moved = run.status == "waiting";
        run.status = "running";
        return moved;
    }
    fresh = made_ask(given, stamp_after(0));
    if fresh.ref == run.ask.ref {
        return False;
    }
    if run.ask.ref {
        close_ask(run);
    }
    run.ask = fresh;
    run.ask_until = stamp_after(ASK_SECONDS);
    stretch_run_tokens(
        jid(run), stamp_after(ASK_SECONDS + RUN_SECONDS + TOKEN_SECONDS)
    );
    moved = run.status != "waiting";
    run.status = "waiting";
    return moved;
}

impl take_sync(run: AgentRun, said: dict[str, any]) -> Response {
    sent = said.get("events", []);
    if not good_events(sent) {
        return turned_away(400, "bad_events");
    }
    given = said.get("ask");
    if given is not None and not good_ask(given) {
        return turned_away(400, "bad_ask");
    }
    store_events(run, sent, EVENTS_CAP);
    keep_usage(run, said.get("usage"));
    keep_steps(run, said.get("usage"));
    note_limit(run);
    if keep_ask(run, given) {
        settle_run_task(home_of(run), run, now_iso());
    }
    if not run.cancel {
        renew_lease(run);
    }
    held: RunAsk = run.ask;
    answer = {"ref": held.ref, "option": held.answer} if held.answer else None;
    came = fresh_token(home_of(run), run)
        if said.get("fresh_token") == True and not run.cancel
        else None;
    return reply(
        200,
        {
            "ok": True,
            "stored": run.seq,
            "cancel": run.cancel,
            "answer": answer,
            "repo_token": came,
        },
    );
}

impl take_result(run: AgentRun, said: dict[str, any]) -> Response {
    stop = sent_text(said, "stop", RESULT_TEXT["stop"]);
    if not stop {
        return turned_away(400, "bad_result");
    }
    if not run.result.stop {
        run.result = kept_result(said);
        keep_usage(run, said.get("usage"));
        keep_steps(run, said.get("usage"));
    }
    return reply(200, {"ok": True});
}

impl kept_result(said: dict[str, any]) -> RunResult {
    files = said.get("files");
    return RunResult(
        stop=sent_text(said, "stop", RESULT_TEXT["stop"]),
        changed=said.get("changed") == True,
        push=sent_text(said, "push", RESULT_TEXT["push"]),
        branch=sent_text(said, "branch", RESULT_TEXT["branch"]),
        base=sent_text(said, "base", RESULT_TEXT["base"]),
        head_sha=sent_text(said, "head_sha", RESULT_TEXT["head_sha"]),
        files=int(files) if counted(files) else 0,
        summary=sent_text(said, "summary", RESULT_TEXT["summary"]),
        error=sent_text(said, "error", RESULT_TEXT["error"]),
    );
}

impl ended_turns(chat: ChatSession, sent: list[dict[str, any]]) {
    for e in sent {
        ref = e.get("ref");
        if e["kind"] == "turn" and isinstance(ref, str) and ref.isdigit() {
            n = int(ref);
            if chat.answered < n <= len(chat.asks) {
                chat.answered = n;
                chat.taken = max(chat.taken, n);
                chat.last_at = now_iso();
            }
        }
    }
}

impl next_prompt(chat: ChatSession, took: int) -> dict[str, any] | None {
    after = max(took, chat.halt, chat.answered);
    for a in chat.asks {
        if a.n > after {
            return {"n": a.n, "text": a.text};
        }
    }
    return None;
}

impl take_chat_sync(chat: ChatSession, said: dict[str, any]) -> Response {
    sent = said.get("events", []);
    if not good_events(sent) {
        return turned_away(400, "bad_events");
    }
    store_events(chat, sent, EVENTS_CAP);
    ended_turns(chat, sent);
    keep_usage(chat, said.get("usage"));
    took = said.get("took");
    took = took if isinstance(took, int) and not isinstance(took, bool) else 0;
    if chat.taken < took <= len(chat.asks) {
        chat.taken = took;
    }
    if said.get("ready") == True and not chat.ready {
        chat.ready = True;
    }
    if not chat.cancel {
        renew_lease(chat);
    }
    return reply(
        200,
        {
            "ok": True,
            "stored": chat.seq,
            "cancel": chat.cancel,
            "answer": None,
            "prompt": next_prompt(chat, took),
            "halt": chat.halt,
        },
    );
}

impl take_chat_result(chat: ChatSession, said: dict[str, any]) -> Response {
    if not sent_text(said, "stop", RESULT_TEXT["stop"]) {
        return turned_away(400, "bad_result");
    }
    if not chat.result.stop {
        chat.result = kept_result(said);
        keep_usage(chat, said.get("usage"));
    }
    return reply(200, {"ok": True});
}

impl run_sync(asked: Request) -> Response {
    return with_run(asked, take_sync, take_chat_sync);
}

impl run_result(asked: Request) -> Response {
    return with_run(asked, take_result, take_chat_result);
}
