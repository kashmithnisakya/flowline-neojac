impl say(text: str) {
    print("bridge: " + text, file=sys.stderr, flush=True);
}

impl secrets_of(job: dict[str, any]) -> list[str] {
    agent: dict[str, any] = job["agent"];
    key = (agent.get("sign_in") or {}).get("key");
    held = [*job["tokens"].values(), *agent["env"].values(), key, job["repo"].get("clone_token")];
    return [str(s) for s in held if s and len(str(s)) >= SECRET_CHARS];
}

impl made_run(job: dict[str, any], work: str, kept: str, agent_user: str) -> Run {
    folder = os.path.realpath(work);
    return Run(
        job=job,
        work=folder,
        kept=kept,
        agent_user=agent_user,
        relay=Relay(seq=int(job["seq"]), folder=folder, secrets=secrets_of(job)),
        line=Line(
            base=str(job["flowline"]),
            token=str(job["tokens"]["bridge"]),
            attempt=int(job["attempt"]),
            took=int((job.get("chat") or {}).get("took") or 0),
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
            "headers": [{"name": "Authorization", "value": "Bearer " + str(self.mcp_token())}],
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
    if update.get("sessionUpdate") == "current_mode_update" and ask_mode and mode != ask_mode {
        self.agent.fail("The coding agent left the mode it was started in.");
        return;
    }
    self.relay.hear(update);
}

impl Run.asked(params: dict[str, any]) -> dict[str, any] {
    if self.stopping {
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
    step = params.get("toolCall");
    if isinstance(step, dict) and step.get("toolCallId") {
        self.relay.hear({**step, "sessionUpdate": "tool_call_update"});
        self.relay.refused(str(step["toolCallId"]), said.why);
    }
    return refusal(params.get("options"));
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
    self.agent = self.made_agent();
    await self.agent.start();
    try {
        row = self.job["agent"];
        ask_mode = str(row.get("ask_mode") or "");
        opening = self.agent.open(
            self.servers, ask_mode, row.get("session_meta") or {}, row.get("sign_in") or {}
        );
        await asyncio.wait_for(opening, OPEN_SECONDS);
    } except TimeoutError {
        raise AgentFailed("The coding agent did not start in time.");
    }
}

impl Run.drive -> str {
    repo: dict[str, any] = self.job["repo"];
    if repo {
        try {
            self.checkout = await clone(repo, self.work, self.kept, self.may_edit());
        } except GitFailed as e {
            raise GitFailed("The repository could not be cloned: " + str(e));
        }
        made = self.checkout;
        self.relay.notice(f"Cloned {repo['full_name']} at {made.base}, commit {made.head[:7]}");
    }
    if self.job.get("chat") {
        return await self.chat();
    }
    await self.open_agent();
    done = await self.agent.prompt(str(self.job["prompt"]));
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
    return "cancelled" if self.line.cancelled else "time_limit";
}

impl Run.hand_over(stop: str, error: str) -> int {
    files = 0;
    if self.checkout is not None {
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
    beat = asyncio.create_task(self.line.keep(self.relay));
    told = asyncio.create_task(self.line.news.wait());
    doing = asyncio.create_task(self.drive());
    await asyncio.wait([doing, told], timeout=minutes * 60, return_when=asyncio.FIRST_COMPLETED);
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
    if stop == "time_limit" and not self.job.get("chat") {
        error = f"Stopped at its time limit of {minutes:g} minutes.";
    }
    if self.agent is not None {
        await self.agent.end();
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
