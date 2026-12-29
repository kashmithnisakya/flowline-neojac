impl anyOpen(runs: list[AgentRunView]) -> bool {
    for r in runs {
        if r.status in ["queued", "running", "waiting"] {
            return True;
        }
    }
    return False;
}

impl codingStatus(run: AgentRunView) -> str {
    if run.status == "running" {
        return "Stopping" if run.cancel else "Working";
    }
    if run.status == "waiting" {
        if run.cancel {
            return "Stopping";
        }
        return "Answered" if run.ask.answer else "Asking";
    }
    if run.status == "queued" {
        return "Retrying" if run.attempts > 0 else "Queued";
    }
    return run.status[:1].upper() + run.status[1:];
}

impl codingLine(run: AgentRunView) -> str {
    if run.status in ["running", "waiting"] and run.cancel {
        return "Stopping. This takes a few seconds, "
            + str(RUN_LIMITS["lease_seconds"])
            + " at most.";
    }
    if run.status == "waiting" {
        if run.ask.answer {
            return "The agent goes on in a few seconds.";
        }
        return "It asks before it goes on. If nobody answers by "
            + clockAt(run.ask_until)
            + ", the run fails.";
    }
    if run.status == "running" {
        if not run.may_edit {
            return "Reading " + run.pr_repo + ". It cannot change files.";
        }
        if not asksFirst(run.agent) {
            return "Working in "
                + run.pr_repo
                + ". "
                + codingAgent(run.agent)
                + " does not ask before it changes a file.";
        }
        return "Working in " + run.pr_repo + ". It may change files there.";
    }
    if run.status == "queued" {
        if run.attempts > 0 {
            return "Attempt "
                + str(run.attempts + 1)
                + " starts soon. "
                + (run.error or "The last try failed.");
        }
        return "Waiting to start in " + run.pr_repo + ".";
    }
    if run.status == "done" {
        if run.pr_number > 0 {
            return ("Opened" if run.pushed else "Worked on")
                + " pull request #"
                + str(run.pr_number)
                + " in "
                + run.pr_repo
                + ".";
        }
        return "Finished in " + run.pr_repo + ".";
    }
    return run.error;
}

impl codingAgent(key: str) -> str {
    for known in ACP_AGENTS {
        if known["key"] == key {
            return known["name"];
        }
    }
    return key;
}

impl asksFirst(key: str) -> bool {
    for known in ACP_AGENTS {
        if known["key"] == key {
            return bool(known["asks"]);
        }
    }
    return True;
}

impl leadOf(summary: str) -> str {
    for part in summary.split("\n\n") {
        said = part.strip();
        if said and not said.startswith("#") {
            return said;
        }
    }
    return summary.strip();
}

impl answerWord(option: AskOption) -> str {
    if option.kind in ANSWER_WORDS {
        return ANSWER_WORDS[option.kind];
    }
    return option.name or option.id;
}

impl askWord(asked: RunAsk, option: AskOption) -> str {
    if asked.tool == "push" and option.name {
        return option.name;
    }
    return answerWord(option);
}

impl answerOf(asked: RunAsk, optionId: str) -> str {
    for o in asked.options {
        if o.id == optionId {
            return askWord(asked, o);
        }
    }
    return optionId;
}

impl askTitle(asked: RunAsk) -> str {
    said = asked.title.replace("`", "");
    if not said {
        return "The agent asks to go on";
    }
    if asked.body
        and not asked.body.startswith("--- ")
        and sameWords(said, asked.body)
    {
        return "Run a command";
    }
    return said;
}

impl clockAt(iso: str) -> str {
    d = new(Date, iso);
    if not iso or isNaN(d.getTime()) {
        return "the end of its time";
    }
    return str(d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}));
}

impl stampAt(iso: str) -> str {
    d = new(Date, iso);
    if not iso or isNaN(d.getTime()) {
        return "";
    }
    return str(d.toLocaleString());
}

impl answerAsk(runId: str, ref: str, option: str) -> str {
    result = await (root spawn AnswerPermission(run_id=runId, ref=ref, option=option));
    said: dict[str, any] = result.reports[0] if result.reports else {};
    if "ok" in said and said["ok"] {
        return "";
    }
    return str(said["message"]) if "message" in said else "The answer was not kept.";
}

impl actOn(runId: str, retry: bool) -> bool {
    try {
        if retry {
            await (root spawn RetryRun(run_id=runId));
        } else {
            await (root spawn CancelRun(run_id=runId));
        }
    } except Exception as e {
        return False;
    }
    return True;
}

impl sameWords(one: str, other: str) -> bool {
    return "".join(one.split()) == "".join(other.split());
}

impl eventsAfter(runId: str, after: int) -> RunEventPage {
    result = await (
        root spawn ListRunEvents(run_id=runId, after=after, page_size=EVENTS_AT_ONCE)
    );
    if not result.reports {
        return RunEventPage(rows=[], last_seq=after);
    }
    return decode[RunEventPage](result.reports[0]);
}

impl mergeEvents(
    held: list[RunEventView], fresh: list[RunEventView]
) -> list[RunEventView] {
    places: dict[str, int] = {};
    merged: list[RunEventView] = [];
    for row in held + fresh {
        spot = str(row.first_seq);
        if spot in places {
            merged[places[spot]] = row;
        } else {
            places[spot] = len(merged);
            merged.append(row);
        }
    }
    return sorted(merged, key=lambda (row: RunEventView) -> int { row.first_seq });
}

impl planOf(rows: list[RunEventView], attempt: int) -> list[PlanEntry] {
    body = "";
    for row in rows {
        if row.kind == "plan" and row.attempt == attempt {
            body = row.body;
        }
    }
    if not body {
        return [];
    }
    try {
        return [
            PlanEntry(text=e["text"], status=e["status"])
            for e in decode[list[dict[str, str]]](JSON.parse(body))
        ];
    } except Exception as e {
        return [];
    }
}

impl timeline(rows: list[RunEventView]) -> list[RunMoment] {
    out: list[RunMoment] = [];
    trying = rows[0].attempt if len(rows) > 0 else 0;
    for row in rows {
        if row.kind == "plan" {
            continue;
        }
        if row.attempt != trying {
            trying = row.attempt;
            out.append(RunMoment(key="try-" + str(trying), kind="attempt", row=row));
        }
        if row.kind == "message" and len(out) > 0 {
            last = out[len(out) - 1];
            if last.kind == "message" and last.row.ref == row.ref {
                last.text = last.text + row.body;
                continue;
            }
        }
        out.append(
            RunMoment(key=str(row.first_seq), kind=row.kind, row=row, text=row.body)
        );
    }
    return out;
}

impl costText(usd: float) -> str {
    if usd < 0.01 {
        return "under $0.01";
    }
    return f"${usd:.2f}";
}

impl shortTime(seconds: int) -> str {
    if seconds < 60 {
        return str(seconds) + " s";
    }
    return str(Math.floor(seconds / 60)) + " min";
}

impl workedSeconds(run: AgentRunView, clock: float) -> int {
    if not run.started_at or run.status == "queued" {
        return 0;
    }
    until = Date.parse(run.finished_at) if run.finished_at else clock;
    held = run.waited * 1000;
    if run.status == "waiting" and run.ask.asked_at {
        held = held + Math.max(0, until - Date.parse(run.ask.asked_at));
    }
    return Math.max(0, Math.floor((until - Date.parse(run.started_at) - held) / 1000));
}

impl timeFact(run: AgentRunView, clock: float, running: bool) -> str {
    spent = workedSeconds(run, clock);
    limit = run.limits.seconds;
    if spent <= 0 and not running {
        return "";
    }
    if limit <= 0 {
        return shortTime(spent) + (" so far" if running else "");
    }
    if spent >= 60 and limit % 60 == 0 {
        return str(Math.floor(spent / 60))
            + " of "
            + str(Math.floor(limit / 60))
            + " min";
    }
    return shortTime(spent) + " of " + shortTime(limit);
}

impl costFact(run: AgentRunView, running: bool) -> str {
    cents = run.limits.cost_cents;
    if cents <= 0 {
        return costText(run.cost_usd) if run.cost_usd > 0 else "";
    }
    cap = f"${cents / 100:.2f}";
    if run.cost_usd > 0 {
        return costText(run.cost_usd) + " of " + cap;
    }
    return "up to " + cap if running else "";
}

impl runFacts(run: AgentRunView, clock: float) -> list[str] {
    running = run.status in ["running", "waiting"];
    steps = str(run.steps) + " of " + str(run.limits.steps) + " steps";
    tokens = run.tokens_in + run.tokens_out;
    facts = [
        "Attempt " + str(run.attempts) if run.attempts > 1 else "",
        codingAgent(run.agent) if run.agent else "",
        run.model.split(":")[-1] if run.model else "",
        timeFact(run, clock, running),
        steps if run.limits.steps > 0 and (running or run.steps > 0) else "",
        f"{tokens:,} tokens" if tokens > 0 else "",
        costFact(run, running),
    ];
    return [f for f in facts if f];
}
