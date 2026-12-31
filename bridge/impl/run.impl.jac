impl say(text: str) {
    print("bridge: " + text, file=sys.stderr, flush=True);
}

impl secrets_of(job: dict[str, any]) -> list[str] {
    agent: dict[str, any] = job["agent"];
    key = (agent.get("sign_in") or {}).get("key");
    lend: dict[str, any] = agent.get("lend") or {};
    repo = job["repo"];
    held = [
        *job["tokens"].values(),
        *agent["env"].values(),
        key,
        lend.get("key"),
        lend.get("stand_in"),
        repo.get("clone_token"),
        repo.get("proxy_key"),
    ];
    return [str(s) for s in held if s and len(str(s)) >= SECRET_CHARS];
}

impl made_run(job: dict[str, any], work: str, kept: str, agent_user: str) -> Run {
    folder = os.path.realpath(work);
    lend: dict[str, any] = job["agent"].get("lend") or {};
    if lend and not lend.get("stand_in") {
        lend["stand_in"] = made_stand_in();
    }
    return Run(
        job=job,
        work=folder,
        kept=kept,
        agent_user=agent_user,
        relay=Relay(
            seq=int(job["seq"]),
            folder=folder,
            secrets=secrets_of(job),
            most=int(job["limits"].get("events") or EVENTS_MOST),
        ),
        line=Line(
            base=str(job["flowline"]),
            token=str(job["tokens"]["bridge"]),
            attempt=int(job["attempt"]),
            took=int((job.get("chat") or {}).get("took") or 0),
            git_token=str(job["repo"].get("clone_token") or ""),
            fresh_after=float(job["repo"].get("fresh_seconds") or 0),
            git_since=time.monotonic(),
        ),
    );
}

impl Run.servers(over_http: bool) -> list[dict[str, any]] {
    if not over_http {
        self.relay.notice("This agent cannot reach Flowline's tools");
        return [];
    }
    return [
        {
            "type": "http",
            "name": "flowline",
            "url": str(self.job["flowline"]).rstrip("/") + "/mcp",
            "headers": [
                {"name": "Authorization", "value": "Bearer " + str(self.mcp_token())},
            ],
        },
    ];
}

impl Run.mcp_token -> str {
    tokens: dict[str, any] = self.job["tokens"];
    return str(tokens.get("agent") or tokens.get("chat") or "");
}

impl Run.heard(update: dict[str, any]) {
    mode = update.get("currentModeId");
    ask_mode = self.job["agent"].get("ask_mode");
    if update.get("sessionUpdate") == "current_mode_update"
        and ask_mode
        and mode != ask_mode
    {
        self.agent.fail("The coding agent left the mode it was started in.");
        return;
    }
    self.relay.hear(update);
    self.check_limits();
}

impl Run.check_limits {
    steps = int(self.job["limits"].get("steps") or 0);
    if self.limit or self.ended() {
        return;
    }
    if steps > 0 and self.relay.steps > steps {
        self.limit = "step_limit";
    } elif self.cost_over() {
        self.limit = "cost_limit";
    }
    if self.limit {
        self.line.news.set();
    }
}

impl Run.cost_over -> bool {
    cents = int(self.job["limits"].get("cost_cents") or 0);
    cost = self.relay.usage.get("cost");
    amount = cost.get("amount") if isinstance(cost, dict) else None;
    if cents <= 0 or isinstance(amount, bool) {
        return False;
    }
    return (isinstance(amount, int) or isinstance(amount, float))
        and amount * 100 >= cents;
}

impl Run.asked(params: dict[str, any]) -> dict[str, any] {
    if self.ended() {
        return {"outcome": "cancelled"};
    }
    said = decide(params, self.rules(), self.work);
    if said.say == "allow" {
        allowed = allowance(params.get("options"));
        if allowed {
            return allowed;
        }
        said = Verdict(say="reject", why=NO_ONCE);
    }
    given = params.get("toolCall");
    step: dict[str, any] = given if isinstance(given, dict) else {};
    if said.say == "ask" and step.get("toolCallId") and not self.job.get("chat") {
        return await self.ask_person(params, step);
    }
    if step.get("toolCallId") {
        self.relay.hear({**step, "sessionUpdate": "tool_call_update"});
        self.relay.refused(str(step["toolCallId"]), said.why);
    }
    return refusal(params.get("options"));
}

impl Run.ask_person(params: dict[str, any], step: dict[str, any]) -> dict[str, any] {
    ref = str(step["toolCallId"]);
    offered = once_options(params.get("options"));
    self.relay.hear({**step, "sessionUpdate": "tool_call_update"});
    if not [o for o in offered if o["kind"] == "allow_once"] {
        self.relay.refused(ref, NO_ONCE);
        return refusal(params.get("options"));
    }
    limits: dict[str, any] = self.job["limits"];
    most = int(limits.get("diff_bytes") or DIFF_CHARS);
    chosen = await self.wait_for(self.relay.ask_of(step, offered, most));
    picked = [o for o in offered if o["id"] == chosen];
    if picked {
        if picked[0]["kind"] == "allow_once" {
            self.relay.allowed(ref);
        } else {
            self.relay.refused(ref, SAID_NO);
        }
        return {"outcome": "selected", "optionId": chosen};
    }
    if self.ended() {
        return {"outcome": "cancelled"};
    }
    self.relay.refused(ref, NO_ANSWER);
    return refusal(params.get("options"));
}

impl Run.wait_for(asked: dict[str, any]) -> str {
    limits: dict[str, any] = self.job["limits"];
    window = float(limits.get("ask_minutes") or 30) * 60;
    window = window + min(window, ASK_SLACK_SECONDS);
    chosen = "";
    await self.one_ask.acquire();
    try {
        if self.ended() {
            return "";
        }
        clock = asyncio.get_running_loop();
        self.line.answer = "";
        self.line.ask = asked;
        self.line.hurry();
        self.asking_since = clock.time();
        while not chosen
            and not self.ended()
            and clock.time() - self.asking_since < window
        {
            await asyncio.sleep(ASK_CHECK_SECONDS);
            chosen = self.line.answer;
        }
        self.paused += clock.time() - self.asking_since;
        self.asking_since = 0.0;
        self.line.ask = {};
        self.line.answer = "";
        self.line.hurry();
    } finally {
        self.one_ask.release();
    }
    return chosen;
}

impl Run.ended -> bool {
    return self.stopping or self.line.cancelled or bool(self.line.gone);
}

impl Run.worked -> float {
    now = asyncio.get_running_loop().time();
    held = self.paused + (now - self.asking_since if self.asking_since else 0.0);
    return now - self.began - held;
}

impl Run.keep_time(doing: asyncio.Task[str], told: asyncio.Task[any], seconds: float) {
    while not doing.done() and not told.done() {
        left = seconds - self.worked();
        if left <= 0 {
            return;
        }
        await asyncio.wait(
            [doing, told], timeout=left, return_when=asyncio.FIRST_COMPLETED
        );
    }
}

impl Run.rules -> dict[str, any] {
    given = self.job.get("policy");
    return given if isinstance(given, dict) and not self.job.get("chat") else {};
}

impl Run.may_edit -> bool {
    return self.rules().get("edit") == True;
}

impl Run.made_agent -> Agent {
    row = self.job["agent"];
    around = surroundings();
    command = [str(word) for word in row["command"]];
    if self.agent_user {
        around["HOME"] = pwd.getpwnam(self.agent_user).pw_dir;
        command = [
            "setpriv",
            "--reuid",
            self.agent_user,
            "--regid",
            self.agent_user,
            "--init-groups",
            "--inh-caps=-all",
            "--ambient-caps=-all",
            "--",
            *command,
        ];
    }
    open_env: dict[str, any] = row.get("open_env") or {};
    given = {str(k): str(v) for (k, v) in {**open_env, **row["env"]}.items()};
    lend: dict[str, any] = row.get("lend") or {};
    if lend and self.door is not None {
        given[str(lend["key_env"])] = self.door.stand_in;
        given[str(lend["base_env"])] = self.door.url;
        given["NO_PROXY"] = DOOR_HOST;
        given["no_proxy"] = DOOR_HOST;
    }
    return Agent(
        command=command,
        env={**around, "LANG": "C.UTF-8", **given},
        cwd=self.work,
        on_update=self.heard,
        on_ask=self.asked,
    );
}

impl Run.count_tokens(done: dict[str, any]) {
    spent = done.get("usage");
    if not isinstance(spent, dict) {
        return;
    }
    read = 0;
    for key in ["inputTokens", "cachedReadTokens", "cachedWriteTokens"] {
        read += int(spent.get(key) or 0);
    }
    self.relay.usage["tokens_in"] = int(self.relay.usage.get("tokens_in") or 0) + read;
    self.relay.usage["tokens_out"] = int(self.relay.usage.get("tokens_out") or 0)
        + int(spent.get("outputTokens") or 0);
}

impl Run.open_agent {
    lend: dict[str, any] = self.job["agent"].get("lend") or {};
    if lend and self.door is None {
        self.door = made_door(lend, str(self.job["repo"].get("proxy_key") or ""));
        await self.door.open();
    }
    self.agent = self.made_agent();
    await self.agent.start();
    try {
        row = self.job["agent"];
        ask_mode = str(row.get("ask_mode") or "");
        opening = self.agent.open(
            self.servers,
            ask_mode,
            row.get("session_meta") or {},
            row.get("sign_in") or {},
        );
        await asyncio.wait_for(opening, OPEN_SECONDS);
    } except TimeoutError {
        raise AgentFailed("The coding agent did not start in time.");
    }
}

impl Run.drive -> str {
    repo: dict[str, any] = self.job["repo"];
    if repo.get("clone_url") {
        try {
            self.checkout = await clone(repo, self.work, self.kept, self.may_edit());
        } except GitFailed as e {
            raise GitFailed("The repository could not be cloned: " + str(e));
        }
        made = self.checkout;
        number = int(repo.get("pr_number") or 0);
        at = f"pull request #{number}'s head" if number > 0 else made.base;
        self.relay.notice(
            f"Cloned {repo['full_name']} at {at}, commit {made.head[:7]}"
        );
    }
    if self.job.get("chat") {
        return await self.chat();
    }
    await self.open_agent();
    done = await self.agent.prompt(str(self.job["prompt"]) + self.pr_line());
    self.count_tokens(done);
    return str(done.get("stopReason") or "end_turn");
}

impl Run.turn(n: int, text: str, seconds: float) -> str {
    until = asyncio.get_running_loop().time() + seconds;
    doing = asyncio.create_task(self.agent.prompt(text));
    stop = "";
    while not doing.done() and not stop {
        await asyncio.wait([doing], timeout=TURN_CHECK_SECONDS);
        if doing.done() {
            break;
        }
        if self.line.halt >= n or self.line.cancelled or self.line.gone {
            stop = "cancelled";
        } elif asyncio.get_running_loop().time() > until {
            stop = "time_limit";
        }
    }
    if stop {
        self.agent.cancel();
        await asyncio.wait([doing], timeout=CANCEL_SECONDS);
        if not doing.done() {
            doing.cancel();
            raise AgentFailed("The coding agent did not stop when asked.");
        }
    }
    done = doing.result();
    self.count_tokens(done);
    said = str(done.get("stopReason") or "end_turn");
    return "time_limit" if stop == "time_limit" else said;
}

impl Run.chat -> str {
    talk: dict[str, any] = self.job["chat"];
    await self.open_agent();
    self.line.ready = True;
    self.line.hurry();
    preface = str(talk.get("preface") or "");
    idle = float(talk.get("idle_minutes") or 10) * 60;
    turn_seconds = float(self.job["limits"].get("turn_minutes") or 30) * 60;
    while True {
        asked = await self.line.next_prompt(idle);
        if asked is None {
            return "cancelled" if self.line.cancelled else "idle";
        }
        n = int(asked["n"]);
        stop = await self.turn(n, preface + str(asked["text"]), turn_seconds);
        preface = "";
        self.relay.end_words();
        self.relay.add({"kind": "turn", "ref": str(n), "status": stop});
        self.line.hurry();
    }
}

impl Run.stop(doing: asyncio.Task[str]) -> str {
    self.stopping = True;
    if self.agent is not None {
        self.agent.cancel();
        await asyncio.wait([doing], timeout=CANCEL_SECONDS);
    }
    return "cancelled" if self.line.cancelled else (self.limit or "time_limit");
}

impl Run.pr_line -> str {
    number = int(self.job["repo"].get("pr_number") or 0);
    if number <= 0 or self.checkout is None {
        return "";
    }
    base = self.checkout.base;
    return f"\n\n"
        f"# The pull request\n\n"
        f"The checkout is pull request #{number}'s head, on a branch "
        + f"of its own. The branch it goes into, {base}, is beside it: `git diff "
            f"{base}...HEAD` "
        + "shows the pull request's change.";
}

impl Run.hold(diff: str, sizes: dict[str, int] = {}) -> str {
    branch = str(self.job["repo"]["branch"]);
    follow = int(self.job["repo"].get("pr_number") or 0)
        if int(self.job["repo"].get("follow_up") or 0) > 0
        else 0;
    most = int(self.job["limits"].get("diff_bytes") or DIFF_CHARS);
    return await self.wait_for({
        "ref": "push",
        "tool": "push",
        "title": f"Push {changed_files(self.files)} to {branch} and open a pull request"
            if not follow
            else f"Push {changed_files(self.files)} to {branch}, onto pull request "
                f"#{follow}",
        "body": shown_diff(self.relay.hide(diff), most, sizes),
        "options": ONTO_OPTIONS if follow else PUSH_OPTIONS,
    });
}

impl Run.ship -> str {
    repo: dict[str, any] = self.job["repo"];
    if self.checkout is None or not self.may_edit() {
        return "";
    }
    try {
        self.files = await self.checkout.changes();
    } except GitFailed as e {
        return "What changed could not be read: " + str(e);
    }
    if self.files == 0 or repo.get("push") != True {
        return "";
    }
    diff = "";
    try {
        diff = await self.checkout.staged();
    } except GitFailed as e {
        return "The change could not be read: " + str(e);
    }
    held = self.relay.hide(diff) != diff;
    sizes: dict[str, int] = {};
    try {
        held = held or await self.checkout.holds(self.relay.secrets);
        sizes = await self.checkout.sizes(binary_paths(diff));
    } except GitFailed as e {
        return "The change could not be read: " + str(e);
    }
    if held {
        self.shipped = {"push": "failed"};
        return HOLDS_SECRET;
    }
    if self.rules().get("mode") != "apply" {
        said = await self.hold(diff, sizes);
        if said == "keep" {
            self.shipped = {"push": "declined"};
            self.relay.notice(
                "A person said no to the push. Nothing left the sandbox."
            );
        }
        if said != "push" {
            return "";
        }
    }
    branch = str(repo["branch"]);
    sha = "";
    try {
        sha = await self.checkout.commit(
            repo.get("author") or {}, str(repo.get("message") or "")
        );
    } except GitFailed as e {
        self.shipped = {"push": "failed"};
        return "The change could not be committed: " + str(e);
    }
    try {
        await self.checkout.push(str(repo["clone_url"]), self.line.git_token, branch);
    } except GitFailed as e {
        self.shipped = {"push": "failed"};
        return "The push was refused: " + str(e);
    }
    self.shipped = {
        "push": "pushed",
        "branch": branch,
        "head_sha": sha,
        "base": self.checkout.base,
    };
    self.relay.notice(
        f"Pushed {changed_files(self.files)} to {branch}, commit {sha[:7]}"
    );
    return "";
}

impl Run.hand_over(stop: str, error: str) -> int {
    files = max(self.files, 0);
    if self.checkout is not None and self.files < 0 {
        try {
            files = await self.checkout.changes();
        } except GitFailed as e {
            error = error or "What changed could not be read: " + str(e);
        }
    }
    if error {
        say(self.relay.hide(error));
        for row in self.agent.log if self.agent is not None else [] {
            say("agent: " + self.relay.hide(row));
        }
    }
    self.relay.end_words();
    result = {
        "stop": stop,
        "changed": files > 0,
        "files": files,
        "summary": self.relay.hide(self.relay.summary),
        "error": self.relay.hide(error),
        "usage": self.relay.usage,
        **self.shipped,
    };
    if await self.line.finish(self.relay, result, REPORT_SECONDS) {
        say("reported " + stop);
        return 0;
    }
    say("the result was not taken: " + (self.line.gone or "no answer in time"));
    return 1;
}

impl Run.go -> int {
    minutes = float(self.job["limits"]["minutes"]);
    self.began = asyncio.get_running_loop().time();
    beat = asyncio.create_task(self.line.keep(self.relay));
    told = asyncio.create_task(self.line.news.wait());
    doing = asyncio.create_task(self.drive());
    await self.keep_time(doing, told, minutes * 60);
    stop = "";
    error = "";
    if not doing.done() and not self.line.gone {
        stop = await self.stop(doing);
    }
    if doing.done() {
        try {
            stop = stop or doing.result();
        } except (GitFailed, AgentFailed) as e {
            error = "" if stop else str(e);
        } except Exception as e {
            say(type(e).__name__ + ": " + self.relay.hide(str(e)));
            error = "" if stop else "The bridge failed: " + type(e).__name__;
        }
    } else {
        doing.cancel();
        await asyncio.wait([doing]);
    }
    if not self.job.get("chat")
        and stop not in ["end_turn", "cancelled", *LIMIT_STOPS]
        and self.cost_over()
    {
        stop = "cost_limit";
    }
    if stop in LIMIT_STOPS and not self.job.get("chat") {
        error = limit_words(stop, self.job["limits"]);
        self.relay.notice(error);
    }
    if self.agent is not None {
        await self.agent.end();
    }
    if self.door is not None {
        self.door.close();
    }
    if stop == "end_turn" and not error and not self.ended() {
        error = await self.ship();
    }
    beat.cancel();
    told.cancel();
    if self.line.gone {
        say("Flowline closed this run: " + self.line.gone);
        return 1;
    }
    return await self.hand_over(stop or "failed", error);
}

impl carry_out(job_file: str, work: str, agent_user: str) -> int {
    with open(job_file, encoding="utf-8") as f {
        job: dict[str, any] = json.load(f);
    }
    kept = os.path.join(os.environ["HOME"], "repo.git");
    return asyncio.run(made_run(job, work, kept, agent_user).go());
}

impl limit_words(stop: str, limits: dict[str, any]) -> str {
    steps = int(limits.get("steps") or 0);
    dollars = int(limits.get("cost_cents") or 0) / 100;
    minutes = float(limits.get("minutes") or 0);
    if stop == "step_limit" {
        return f"Stopped at its step limit of {steps} steps.";
    }
    if stop == "cost_limit" {
        return f"Stopped at its cost limit of ${dollars:.2f}.";
    }
    return f"Stopped at its time limit of {minutes:g} minutes.";
}

impl changed_files(n: int) -> str {
    return f"{n} changed file" + ("" if n == 1 else "s");
}
