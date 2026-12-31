impl Agent.start {
    try {
        self.child = await asyncio.create_subprocess_exec(
            self.command[0],
            *self.command[1:],
            stdin=PIPE,
            stdout=PIPE,
            stderr=PIPE,
            limit=LINE_BYTES,
            cwd=self.cwd,
            env=self.env,
            umask=0o002,
        );
    } except OSError as e {
        raise AgentFailed("The coding agent could not be started: " + str(e.strerror));
    }
    self.ears = [
        asyncio.create_task(self.listen()),
        asyncio.create_task(self.keep_log()),
    ];
}

impl Agent.write(message: dict[str, any]) {
    if self.child is not None and self.child.stdin is not None and not self.ended {
        self.child.stdin.write(
            (json.dumps({"jsonrpc": "2.0", **message}) + "\n").encode()
        );
    }
}

impl Agent.call(method: str, params: dict[str, any]) -> dict[str, any] {
    if self.ended {
        raise AgentFailed("The coding agent stopped by itself.");
    }
    self.last_call += 1;
    number = self.last_call;
    waiting: asyncio.Future[dict[str, any]] = asyncio.get_running_loop().create_future();
    self.calls[number] = waiting;
    self.write({"id": number, "method": method, "params": params});
    said = await waiting;
    failed = said.get("error");
    if isinstance(failed, dict) {
        said_why = str(failed.get("message"));
        if failed.get("code") == SIGN_IN_NEEDED or KEY_REFUSED in said_why {
            raise AgentFailed(
                "The coding agent could not sign in. Check the model key."
            );
        }
        raise AgentFailed("The coding agent refused " + method + ": " + said_why);
    }
    result = said.get("result");
    return result if isinstance(result, dict) else {};
}

impl Agent.listen {
    try {
        while True {
            line = await self.child.stdout.readline();
            if not line {
                break;
            }
            self.take(line);
        }
    } except (OSError, ValueError) {
        self.log.append("bridge: a line from the agent could not be read");
    } finally {
        self.ended = True;
        self.fail("The coding agent stopped by itself.");
    }
}

impl Agent.fail(why: str) {
    for waiting in self.calls.values() {
        if not waiting.done() {
            waiting.set_exception(AgentFailed(why));
        }
    }
}

impl Agent.keep_log {
    try {
        while True {
            line = await self.child.stderr.readline();
            if not line {
                break;
            }
            self.log.append(line.decode("utf-8", "replace").rstrip()[:500]);
            self.log = self.log[-LOG_LINES:];
        }
    } except (OSError, ValueError) {
        self.log.append("bridge: the agent's log could not be read");
    }
}

impl Agent.take(line: bytes) {
    try {
        said: any = json.loads(line.decode("utf-8", "replace"));
    } except ValueError {
        return;
    }
    if not isinstance(said, dict) {
        return;
    }
    params = said.get("params");
    given: dict[str, any] = params if isinstance(params, dict) else {};
    if "method" in said and "id" in said {
        self.answer(said);
    } elif said.get("method") == "session/update" {
        update = given.get("update");
        if isinstance(update, dict) {
            self.on_update(update);
        }
    } elif "method" not in said and said.get("id") in self.calls {
        waiting = self.calls.pop(said["id"]);
        if not waiting.done() {
            waiting.set_result(said);
        }
    }
}

impl Agent.answer(asked: dict[str, any]) {
    params = asked.get("params");
    if asked["method"] == "session/request_permission" and isinstance(params, dict) {
        self.replies = [r for r in self.replies if not r.done()];
        self.replies.append(asyncio.create_task(self.reply(asked["id"], params)));
    } else {
        failed = {"code": NOT_FOUND, "message": "Method not found"};
        self.write({"id": asked["id"], "error": failed});
    }
}

impl Agent.reply(number: any, params: dict[str, any]) {
    outcome: dict[str, any] = {"outcome": "cancelled"};
    try {
        outcome = await self.on_ask(params);
    } except asyncio.CancelledError {
        raise;
    } except Exception as e {
        self.log.append("bridge: an ask could not be answered: " + type(e).__name__);
    }
    self.write({"id": number, "result": {"outcome": outcome}});
}

impl Agent.open(
    servers: Callable[[bool], list[dict[str, any]]],
    ask_mode: str,
    meta: dict[str, any],
    sign_in: dict[str, any],
) {
    hello = await self.call(
        "initialize",
        {
            "protocolVersion": ACP_VERSION,
            "clientCapabilities": {
                "fs": {"readTextFile": False, "writeTextFile": False},
                "terminal": False,
            },
            "clientInfo": {"name": "flowline", "title": "Flowline", "version": "1"},
        },
    );
    if hello.get("protocolVersion") != ACP_VERSION {
        raise AgentFailed("The coding agent speaks another version of the protocol.");
    }
    if sign_in {
        method = str(sign_in["method"]);
        held: dict[str, any] = {method: {"apiKey": sign_in["key"]}};
        await self.call("authenticate", {"methodId": method, "_meta": held});
    }
    offers = hello.get("agentCapabilities");
    mcp = offers.get("mcpCapabilities") if isinstance(offers, dict) else None;
    over_http = isinstance(mcp, dict) and mcp.get("http") == True;
    wanted: dict[str, any] = {"cwd": self.cwd, "mcpServers": servers(over_http)};
    if meta {
        wanted["_meta"] = meta;
    }
    opened = await self.call("session/new", wanted);
    if not opened.get("sessionId") {
        raise AgentFailed("The coding agent opened no session.");
    }
    self.session = str(opened["sessionId"]);
    if ask_mode {
        await self.call(
            "session/set_mode", {"sessionId": self.session, "modeId": ask_mode}
        );
    }
}

impl Agent.prompt(text: str) -> dict[str, any] {
    return await self.call(
        "session/prompt",
        {"sessionId": self.session, "prompt": [{"type": "text", "text": text}]},
    );
}

impl Agent.cancel {
    if self.session {
        self.write({"method": "session/cancel", "params": {"sessionId": self.session}});
    }
}

impl Agent.end {
    if self.child is None {
        return;
    }
    if self.child.returncode is None {
        try {
            self.child.kill();
        } except ProcessLookupError {}
        await self.child.wait();
    }
    for ear in [*self.ears, *self.replies] {
        ear.cancel();
    }
}
