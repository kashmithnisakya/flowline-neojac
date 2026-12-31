impl machine_sandboxes -> int {
    total = 0;
    try {
        total = os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES");
    } except Exception {
        return RUN_LIMITS["sandboxes_at_once"];
    }
    return max(1, int(total // (RUN_LIMITS["memory_mb"] * 1024 * 1024)));
}

impl stamp_after(seconds: int) -> str {
    when = datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
        + datetime.timedelta(seconds=seconds);
    return when.isoformat() + "Z";
}

impl finish(holder: Root, run: AgentRun, status: str, why: str, stamp: str) {
    if run.ask.asked_at {
        run.waited = run.waited + int(max(0.0, minutes_since(run.ask.asked_at) * 60));
    }
    run.status = status;
    run.error = why;
    run.lease_until = "";
    run.ask = RunAsk();
    run.ask_until = "";
    run.finished_at = stamp;
    t = resolve(run.task_id);
    if status == "failed" and isinstance(t, Task) and owned(holder, t) {
        record_task_event(
            holder,
            t,
            "AI " + catalogue_name(run.key).lower() + " failed · " + why,
            stamp,
        );
    }
}

impl settle_tasks(holder: Root, moved: list[AgentRun], stamp: str) {
    by_task: dict[str, dict[str, str]] = {};
    for run in moved {
        if run.task_id not in by_task {
            by_task[run.task_id] = {};
        }
        by_task[run.task_id][jid(run)] = run.status;
    }
    for tid in by_task {
        t = resolve(tid);
        if isinstance(t, Task) and owned(holder, t) {
            settle_ai(holder, t, by_task[tid], stamp);
        }
    }
}

impl edits_here(holder: Root, run: AgentRun, a: Agent) -> bool {
    t = resolve(run.task_id);
    return isinstance(t, Task) and edits_on(holder, t, run.step_id, a, jid(run));
}

impl review_words(said: dict[str, any], number: int) -> str {
    head = "# The review\n\n" + FOLLOW_UP.replace("{number}", str(number));
    if not said.get("ok") {
        return head + " What the reviewers said could not be read from GitHub.";
    }
    if not said.get("text") {
        return head + " GitHub holds no comment from a reviewer with write access.";
    }
    return head
        + " What reviewers with write access said, oldest first:\n\n"
        + str(said["text"]);
}

impl coding_prompt(t: Task, a: Agent, run: AgentRun, edit: bool) -> str {
    parts = [
        "You are in a checkout of " + run.pr_repo + ", the current folder.",
        "# The task\n\n" + t.title,
    ];
    if t.notes.strip() {
        parts.append(t.notes.strip());
    }
    if t.checklist {
        rows = [("- [x] " if i.done else "- [ ] ") + i.text for i in t.checklist];
        parts.append("Its checklist:\n\n" + "\n".join(rows));
    }
    landed = resolve(run.step_id) if run.step_id else None;
    step = landed.name if isinstance(landed, WorkflowStep) else "";
    asked = skill_of(a);
    for (name, value) in {
        "{task.title}": t.title,
        "{task.notes}": t.notes,
        "{step.name}": step,
        "{pr.diff}": "",
    }.items() {
        asked = asked.replace(name, value);
    }
    where = ("The task landed on the step " + step + ".\n\n") if step else "";
    parts.append("# What to do\n\n" + where + asked);
    parts.append("# This run\n\n" + (MAY_EDIT if edit else READ_ONLY));
    return "\n\n".join(parts);
}

impl runner_setup(holder: Root, runner: str, model: str) -> dict[str, any] {
    problem = runner_problem(holder, runner, model);
    if problem {
        return {"error": problem["message"]};
    }
    creds = provider_credentials(holder, model);
    if not creds["ok"] {
        return {"error": creds["error"]};
    }
    row = acp_agent(runner);
    name = model.split(":", 1)[1];
    door = {
        "key": creds["api_key"],
        "to": model_base(str(row["provider"])),
        "header": row["key_header"],
        "key_env": row["key_env"],
        "base_env": row["base_env"],
    };
    return {
        "key": runner,
        "command": row["command"],
        "env": {row["key_env"]: creds["api_key"]}
            if row["key_env"] and not row["base_env"]
            else {},
        "lend": door if row["base_env"] else {},
        "sign_in": {"method": row["sign_in"], "key": creds["api_key"]}
            if row["sign_in"]
            else {},
        "open_env": {row["model_env"]: row["model_value"].replace("{model}", name)}
            if name
            else {},
        "ask_mode": row["ask_mode"],
        "session_meta": row["session_meta"],
    };
}

impl agent_setup(holder: Root, a: Agent) -> dict[str, any] {
    return runner_setup(holder, a.runner, a.model);
}

impl cannot_start(holder: Root, run: AgentRun) -> list[str] {
    t = resolve(run.task_id);
    a = resolve(run.responsibility_id);
    if not isinstance(t, Task) or not owned(holder, t) {
        return ["skipped", "The task is gone."];
    }
    if not isinstance(a, Agent) or not owned(holder, a) or not agent_implements(a) {
        return ["skipped", "The agent is gone."];
    }
    if not agents_started(holder) {
        return ["skipped", "The agents were stopped."];
    }
    trouble = key_trouble(holder, a.model);
    if trouble {
        return ["skipped", trouble[:1].upper() + trouble[1:] + "."];
    }
    if not sandbox_host() {
        return ["skipped", "This server runs no coding agents."];
    }
    if not tokens_left(holder) {
        return ["skipped", "The daily token budget is used up."];
    }
    return [];
}

impl with_budget(meta: dict[str, any], path: list[str], cents: int) -> dict[str, any] {
    if not path or cents <= 0 {
        return meta;
    }
    made: dict[str, any] = copy.deepcopy(meta);
    if len(path) == 1 {
        made[path[0]] = cents / 100;
        return made;
    }
    below = made.get(path[0]);
    made[path[0]] = with_budget(
        below if isinstance(below, dict) else {}, path[1:], cents
    );
    return made;
}

impl limit_words(stop: str, limits: RunLimits) -> str {
    if stop == "time_limit" and limits.seconds > 0 {
        return f"Stopped at its time limit of {limits.seconds / 60:g} minutes.";
    }
    if stop == "step_limit" and limits.steps > 0 {
        return f"Stopped at its step limit of {limits.steps} steps.";
    }
    if stop == "cost_limit" and limits.cost_cents > 0 {
        return f"Stopped at its cost limit of ${limits.cost_cents / 100:.2f}.";
    }
    return STOPPED_EARLY.get(stop, "The coding agent stopped early.");
}

impl passed_limit(run: AgentRun) -> str {
    held: RunLimits = run.limits;
    if held.steps > 0 and run.steps > held.steps {
        return "step_limit";
    }
    if held.cost_cents > 0 and run.cost_usd * 100 >= held.cost_cents {
        return "cost_limit";
    }
    return "";
}

impl token_ask(holder: Root, full_name: str, write: bool) -> dict[str, any] {
    for c in [holder --> [?:GithubConnection]] {
        if c.installation_id > 0 and c.status == "ok" and full_name {
            return {
                "installation": c.installation_id,
                "repo": full_name,
                "write": write,
            };
        }
    }
    return {};
}

impl learn_contents(holder: Root, news: dict[str, str]) -> bool {
    exact = str(news.get("contents") or "");
    least = str(news.get("least") or "");
    for c in [holder --> [?:GithubConnection]] {
        want = exact or (least if c.contents in ["", "none"] else "");
        if c.installation_id > 0 and want and c.contents != want {
            c.contents = want;
            return True;
        }
    }
    return False;
}

impl claim_run(holder: Root, run: AgentRun, now: str) -> dict[str, any] {
    refused = cannot_start(holder, run);
    if refused {
        end_run(holder, run, refused[0], refused[1], now);
        return {};
    }
    t = resolve(run.task_id);
    a = resolve(run.responsibility_id);
    setup = agent_setup(holder, a);
    if setup.get("error") {
        end_run(holder, run, "failed", str(setup["error"]), now);
        return {};
    }
    edit = edits_here(holder, run, a);
    if edit and contents_short(holder) {
        end_run(holder, run, "skipped", NO_CONTENTS, now);
        return {};
    }
    if run.pr_number > 0 and open_pull_of(t, run.pr_repo) != run.pr_number {
        (run.pr_number, run.follow_up) = (0, 0);
    }
    onto = pull_branch(holder, t, run.pr_number, run.pr_repo)
        if run.follow_up > 0 and edit
        else "";
    alone = on_its_own(holder, t);
    prompt = coding_prompt(t, a, run, edit);
    if alone {
        before = before_words(holder, run);
        prompt = prompt
            + ("\n\n" + before if before else "")
            + "\n\n"
            + finish_words(holder, run, edit);
    }
    path: list[str] = acp_agent(a.runner).get("budget_path") or [];
    cents = COST_CENTS if path else 0;
    setup["session_meta"] = with_budget(setup["session_meta"], path, cents);
    run.limits = RunLimits(seconds=RUN_SECONDS, steps=STEPS, cost_cents=cents);
    (run.steps, run.limit_passed, run.limit_passed_at) = (0, "", "");
    run.status = "running";
    run.attempts = run.attempts + 1;
    run.started_at = now;
    run.lease_until = stamp_after(LEASE);
    run.error = "";
    run.cancel = False;
    run.result = RunResult();
    run.ask = RunAsk();
    run.ask_until = "";
    run.waited = 0;
    (run.verdict, run.verdict_note) = ("", "");
    run.may_edit = edit;
    (run.tokens_in, run.tokens_out, run.cost_usd) = (0, 0, 0.0);
    (run.agent, run.model) = (a.runner, a.model);
    run.branch = onto
        or BRANCH_PREFIX
            + "task-"
            + hashlib.sha256(jid(run).encode()).hexdigest()[:8]
            + "-"
            + str(run.attempts);
    return {
        "run": jid(run),
        "attempt": run.attempts,
        "seq": run.seq,
        "flowline": own_address(),
        "tokens": make_run_tokens(
            jid(run), jid(holder), stamp_after(RUN_SECONDS + TOKEN_SECONDS)
        ),
        "repo": {
            "full_name": run.pr_repo,
            "clone_url": GITHUB_WEB + "/" + run.pr_repo + ".git",
            "clone_token": "",
            "fresh_seconds": FRESH_SECONDS,
            "base": run.base,
            "branch": run.branch,
            "pr_number": run.pr_number,
            "follow_up": run.follow_up if onto else 0,
            "push": edit
                and "open_pr" in a.tools
                and (open_pull_of(t, run.pr_repo) == 0 or onto != "")
                and bool(token_ask(holder, run.pr_repo, True)),
            "message": t.title[:200] + "\n\n" + COMMIT_NOTE,
        },
        "agent": setup,
        "prompt": prompt,
        "policy": {
            "edit": edit,
            "mode": "apply" if alone else a.mode,
            "commands": list(a.commands),
            "nobody": alone,
        },
        "limits": {
            "minutes": RUN_SECONDS / 60,
            "ask_minutes": ASK_SECONDS / 60,
            "diff_bytes": RUN_LIMITS["diff_bytes"],
            "steps": STEPS,
            "cost_cents": cents,
            "events": EVENTS_CAP,
        },
    };
}

impl start_run(name: str, job_text: str, ask_text: str) {
    job: dict[str, any] = json.loads(job_text);
    ask: dict[str, any] = json.loads(ask_text);
    news: dict[str, str] = {};
    if ask and job["repo"].get("push") {
        job["repo"]["author"] = bot_author(int(ask["installation"]));
    }
    if ask {
        got = repo_token(
            int(ask["installation"]), str(ask["repo"]), bool(ask["write"])
        );
        if got["ok"] {
            job["repo"]["clone_token"] = got["token"];
            news = {"contents": "write"} if ask["write"] else {"least": "read"};
        } elif ask["write"] {
            with STARTS as held {
                held.starting[name] = "refused" if got["refused"] else "down";
                held.token_news[name] = {
                    "contents": str(got["contents"]),
                    "why": str(got["why"]),
                };
            }
            return;
        } else {
            news = {"contents": str(got["contents"])};
        }
    }
    if ask and int(job["repo"].get("follow_up") or 0) > 0 {
        number = int(job["repo"]["pr_number"]);
        said: dict[str, any] = {"ok": False, "text": ""};
        try {
            said = review_notes(int(ask["installation"]), str(ask["repo"]), number);
        } except Exception as e {
            log().warning("review of " + name + " raised " + type(e).__name__);
        }
        job["prompt"] = str(job["prompt"]) + "\n\n" + review_words(said, number);
    }
    up = "";
    try {
        up = start_sandbox(job);
    } except Exception as e {
        log().warning("sandbox " + name + " raised " + type(e).__name__);
    }
    with STARTS as held {
        held.starting[name] = "up" if up else "down";
        held.token_news[name] = news;
    }
}

impl mint_fresh(name: str, ask_text: str) {
    ask: dict[str, any] = json.loads(ask_text);
    got = repo_token(int(ask["installation"]), str(ask["repo"]), bool(ask["write"]));
    if got["ok"] {
        with STARTS as held {
            if name in held.minting {
                held.fresh[name] = {
                    "token": str(got["token"]),
                    "expires_at": str(got["expires_at"]),
                };
            }
        }
    }
}

impl fresh_token(holder: Root, run: AgentRun) -> dict[str, str] | None {
    name = sandbox_name(jid(run), run.attempts);
    ask = token_ask(holder, run.pr_repo, run.may_edit);
    came: dict[str, str] | None = None;
    mint = False;
    with STARTS as held {
        came = held.fresh.pop(name, None);
        mint = came is None
            and bool(ask)
            and not (
                name in held.minting
                and time.monotonic() - held.minting[name] < FRESH_GAP
            );
        if mint {
            held.minting[name] = time.monotonic();
        }
    }
    if came is not None {
        return came;
    }
    if mint {
        threading.Thread(
            target=mint_fresh,
            args=(name, json.dumps(ask)),
            name="repo-token",
            daemon=True,
        ).start();
    }
    return None;
}

impl end_run(holder: Root, run: AgentRun, status: str, why: str, now: str) {
    ran = run.status in OPEN_RUN;
    void_run_tokens(jid(run));
    if ran {
        note_tokens(holder, run.tokens_in + run.tokens_out);
    }
    finish(holder, run, status, why, now);
    note_run(
        run.key,
        status,
        int(minutes_since(run.started_at) * 60000) if ran else 0,
        jid(holder),
        run.tokens_in,
        run.tokens_out,
        run.cost_usd,
    );
    log().info(
        "coding run workspace="
            + jid(holder)
            + " run="
            + jid(run)
            + " attempt="
            + str(run.attempts)
            + " outcome="
            + status
            + " tokens="
            + str(run.tokens_in + run.tokens_out)
            + " cost_usd="
            + str(round(run.cost_usd, 6)),
    );
}

impl what_came(holder: Root, run: AgentRun) -> str {
    came: RunResult = run.result;
    if not came.changed {
        return "nothing changed";
    }
    what = files_changed(came.files);
    if came.push == "declined" {
        return what + ", not pushed: a person said no";
    }
    if not run.may_edit or came.push {
        return what;
    }
    if run.pr_number > 0 {
        return what
            + ", not pushed: the task already has PR #"
            + str(run.pr_number)
            + ", which Flowline did not open";
    }
    if not token_ask(holder, run.pr_repo, True) {
        return what + ", not pushed: GitHub is not connected";
    }
    return what + ", not pushed";
}

impl settle_run(holder: Root, run: AgentRun, now: str) -> bool {
    came: RunResult = run.result;
    if came.push == "pushed" and came.stop == "end_turn" and run.pr_number == 0 {
        return follow_push(holder, run, now);
    }
    forget_pull(sandbox_name(jid(run), run.attempts));
    run.summary = came.summary;
    run.head_sha = came.head_sha;
    if run.cancel or came.stop == "cancelled" {
        pushed = " The branch "
            + came.branch
            + " was pushed, and no pull request was opened.";
        if run.follow_up > 0 {
            pushed = " The branch "
                + came.branch
                + " was pushed onto PR #"
                + str(run.pr_number)
                + ".";
        }
        end_run(
            holder,
            run,
            "cancelled",
            "Cancelled." + (pushed if came.push == "pushed" else ""),
            now,
        );
        return True;
    }
    if came.stop != "end_turn" {
        why = came.error or limit_words(came.stop, run.limits);
        if came.stop in LIMIT_STOPS {
            why = limit_words(came.stop, run.limits);
        }
        note_refused(holder, run.model, came.error, run.started_at);
        end_run(holder, run, "failed", why, now);
        return True;
    }
    if came.push == "failed" {
        end_run(holder, run, "failed", came.error or "The push was refused.", now);
        return True;
    }
    end_run(holder, run, "done", "", now);
    t = resolve(run.task_id);
    if came.push == "pushed"
        and run.follow_up > 0
        and isinstance(t, Task)
        and owned(holder, t)
    {
        link_pull(
            holder,
            run,
            t,
            {"number": run.pr_number, "url": t.pr_link},
            now,
            "pushed to",
        );
        return True;
    }
    if isinstance(t, Task) and owned(holder, t) {
        what = "AI " + catalogue_name(run.key).lower() + " · " + what_came(holder, run);
        if not follow_verdict(holder, run, t, what, now) {
            record_task_event(holder, t, what, now);
        }
    }
    return True;
}

impl follow_push(holder: Root, run: AgentRun, now: str) -> bool {
    name = sandbox_name(jid(run), run.attempts);
    news = pull_news(name);
    state = str(news.get("state") or "");
    tries = int(news.get("tries") or 0);
    t = resolve(run.task_id);
    alive = isinstance(t, Task) and owned(holder, t);
    if state == "asked"
        or (
            state == "failed"
            and not run.cancel
            and tries < PULL_TRIES
            and not pull_due(news)
        )
    {
        return False;
    }
    pushed = "The branch " + run.result.branch + " was pushed";
    status = "failed";
    why = "";
    if state == "open" {
        status = "done";
        run.pr_number = int(news["number"]);
        run.base = str(news.get("base") or run.result.base);
    } elif run.cancel {
        status = "cancelled";
        why = "Cancelled. " + pushed + ", and no pull request was opened.";
    } elif not alive {
        status = "cancelled";
        why = "The task is gone. " + pushed + ", and no pull request was opened.";
    } elif state == "failed" and tries >= PULL_TRIES {
        why = str(news.get("why") or "GitHub did not open the pull request.")
            + " "
            + pushed
            + ": open its pull request from GitHub.";
    } else {
        ask = pull_ask(holder, run, t);
        if ask {
            ask_pull(name, ask);
            return False;
        }
        why = "GitHub is not connected, so no pull request was opened. " + pushed + ".";
    }
    forget_pull(name);
    run.summary = run.result.summary;
    run.head_sha = run.result.head_sha;
    end_run(holder, run, status, why, now);
    if status == "done" and alive {
        link_pull(holder, run, t, news, now);
    }
    return True;
}

impl lose_run(holder: Root, run: AgentRun, why: str, now: str) {
    tries = run.attempts - run.tries_from;
    if run.cancel {
        end_run(holder, run, "cancelled", "Cancelled.", now);
    } elif run.limit_passed {
        end_run(holder, run, "failed", limit_words(run.limit_passed, run.limits), now);
    } elif tries >= AGENT_LIMITS["max_attempts"] {
        end_run(holder, run, "failed", why, now);
    } else {
        void_run_tokens(jid(run));
        note_tokens(holder, run.tokens_in + run.tokens_out);
        run.status = "queued";
        run.error = why;
        run.lease_until = "";
        run.ask = RunAsk();
        run.ask_until = "";
        run.next_try_at = stamp_after(
            BACKOFF_SECONDS * BACKOFF_STEPS[min(tries, len(BACKOFF_STEPS)) - 1]
        );
    }
}

impl watch_run(holder: Root, run: AgentRun, now: str) -> bool {
    name = sandbox_name(jid(run), run.attempts);
    said = "";
    news: dict[str, str] = {};
    with STARTS as held {
        said = held.starting.get(name, "");
        news = dict(held.token_news.get(name, {}));
    }
    if said == "asked" {
        return False;
    }
    learn_contents(holder, news);
    if run.result.stop {
        return settle_run(holder, run, now);
    }
    if said == "refused" {
        end_run(holder, run, "skipped", str(news.get("why") or NO_CONTENTS), now);
        return True;
    }
    if said == "down" {
        lose_run(
            holder,
            run,
            str(news.get("why") or "The sandbox could not be started."),
            now,
        );
        return True;
    }
    if said == "up" {
        run.started_at = now;
        run.lease_until = stamp_after(LEASE);
        return True;
    }
    kept = isinstance(resolve(run.task_id), Task)
        and agents_started(holder)
        and has_key(holder, run.model);
    if not run.cancel and not kept {
        run.cancel = True;
        return True;
    }
    if run.status == "waiting" and not run.ask.answer and run.ask_until < now {
        end_run(holder, run, "failed", NO_ANSWER, now);
        return True;
    }
    if time.monotonic() - UP_SINCE < LEASE {
        return False;
    }
    if run.lease_until < now {
        lose_run(holder, run, "The sandbox stopped answering.", now);
        return True;
    }
    if run.limit_passed and minutes_since(run.limit_passed_at) * 60 > LEASE {
        end_run(holder, run, "failed", limit_words(run.limit_passed, run.limits), now);
        return True;
    }
    if run.status == "waiting" {
        return False;
    }
    if minutes_since(run.started_at) * 60 - run.waited > RUN_SECONDS + LATE_SECONDS {
        end_run(holder, run, "failed", "The run went past its time limit.", now);
        return True;
    }
    return False;
}

impl sandboxes_up -> int {
    up = 0;
    for root_jid in queued_workspaces(WORKSPACES_AT_ONCE, CODING) {
        holder = workspace_root(root_jid);
        if holder is not None {
            for box in [holder --> [?:AgentRuns]] {
                for state in OPEN_RUN {
                    up += len([
                        r
                        for r in [box --> [?:AgentRun, status == state]]
                        if r.kind == CODING
                    ]);
                }
            }
        }
    }
    for root_jid in queued_workspaces(WORKSPACES_AT_ONCE, CHAT) {
        holder = workspace_root(root_jid);
        if holder is not None {
            for box in [holder --> [?:AgentRuns]] {
                up += len([box --> [?:ChatSession, status == "running"]]);
            }
        }
    }
    return up;
}

impl server_room(free: dict[str, int]) -> int {
    if "left" not in free {
        free["left"] = SANDBOXES - sandboxes_up();
    }
    return max(0, free["left"]);
}

impl paused_here(holder: Root) -> bool {
    for box in [holder --> [?:AgentRuns]] {
        if box.paused {
            return True;
        }
    }
    return False;
}

impl tend(holder: Root, free: dict[str, int]) {
    now = stamp_after(0);
    running: list[AgentRun] = [];
    due: list[AgentRun] = [];
    left = False;
    for box in [holder --> [?:AgentRuns]] {
        for state in OPEN_RUN {
            running.extend([
                r
                for r in [box --> [?:AgentRun, status == state]]
                if r.kind == CODING
            ]);
        }
        for r in [box --> [?:AgentRun, status == "queued"]] {
            if r.kind == CODING {
                left = True;
                if r.next_try_at <= now {
                    due.append(r);
                }
            }
        }
    }
    posting = due_posts(holder);
    if not running and not left and not posting {
        drop_queued(jid(holder), CODING);
        commit();
        return;
    }
    moved: list[AgentRun] = [];
    heard: list[str] = [];
    over: list[str] = [];
    jobs: dict[str, dict[str, any]] = {};
    asks: dict[str, dict[str, any]] = {};
    for run in running {
        name = sandbox_name(jid(run), run.attempts);
        if watch_run(holder, run, now) {
            moved.append(run);
            heard.append(name);
        }
        if run.status not in OPEN_RUN {
            over.append(name);
        }
    }
    room = RUN_LIMITS["sandboxes_at_once"]
        - RUN_LIMITS["chat_sandboxes"]
        - (len(running) - len(over));
    due.sort(key=lambda (r: AgentRun) { r.queued_at + jid(r) });
    if os.environ.get("FLOWLINE_AGENTS_PAUSED") == "1" or paused_here(holder) {
        due = [];
    }
    if due and room > 0 {
        room = min(room, server_room(free));
    }
    for run in due {
        if len(jobs) >= room {
            break;
        }
        job = claim_run(holder, run, now);
        moved.append(run);
        if job {
            jobs[sandbox_name(jid(run), run.attempts)] = job;
            asks[sandbox_name(jid(run), run.attempts)] = token_ask(
                holder, run.pr_repo, run.may_edit
            );
        }
    }
    sent = tend_posts(holder, posting, now);
    if not moved and not sent["wrote"] {
        start_posts(sent);
        return;
    }
    if jobs {
        free["left"] = server_room(free) - len(jobs);
        note_served(jid(holder), CODING, now);
    }
    settle_tasks(holder, moved, now);
    commit();
    with STARTS as held {
        for name in heard {
            held.starting.pop(name, None);
            held.token_news.pop(name, None);
        }
        for name in over {
            held.fresh.pop(name, None);
            held.minting.pop(name, None);
        }
        for name in jobs {
            held.starting[name] = "asked";
        }
    }
    start_posts(sent);
    for name in over {
        threading.Thread(
            target=stop_sandbox, args=(name,), name="sandbox", daemon=True
        ).start();
    }
    for name in jobs {
        threading.Thread(
            target=start_run,
            args=(name, json.dumps(jobs[name]), json.dumps(asks[name])),
            name="sandbox",
            daemon=True,
        ).start();
    }
}

impl retire_reviews(holder: Root) {
    now = stamp_after(0);
    moved: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        for open_state in ["queued", "running"] {
            for r in [box --> [?:AgentRun, status == open_state]] {
                if r.kind == "" {
                    finish(holder, r, "cancelled", NO_REVIEWS, now);
                    moved.append(r);
                }
            }
        }
    }
    settle_tasks(holder, moved, now);
    drop_queued(jid(holder), "");
    commit();
}

impl run_coding_agents {
    free: dict[str, int] = {};
    for root_jid in queued_workspaces(WORKSPACES_AT_ONCE, "") {
        try {
            holder = workspace_root(root_jid);
            if holder is None {
                drop_queued(root_jid, "");
                commit();
            } else {
                retire_reviews(holder);
            }
        } except Exception as e {
            log().warning(
                "old reviews: "
                    + root_jid
                    + " raised "
                    + type(e).__name__
                    + ": "
                    + str(e),
            );
        }
    }
    for root_jid in queued_workspaces(WORKSPACES_AT_ONCE, CODING) {
        try {
            holder = workspace_root(root_jid);
            if holder is None {
                drop_queued(root_jid, CODING);
                commit();
            } else {
                tend(holder, free);
            }
        } except StoreConflict as e {
            log().info("coding runs: " + root_jid + " waits a tick: " + str(e));
        } except Exception as e {
            log().warning(
                "coding runs: "
                    + root_jid
                    + " raised "
                    + type(e).__name__
                    + ": "
                    + str(e),
            );
        }
    }
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.agents");
}
