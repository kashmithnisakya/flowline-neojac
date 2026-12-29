impl Stay.redirect_request(
    req: Request, fp: any, code: int, msg: str, headers: any, newurl: str
) -> Request | None {
    return None;
}

impl post_text(url: str, token: str, text: str) -> tuple[int, str, float] {
    asked = Request(
        url,
        data=text.encode(),
        headers={
            "Authorization": "Bearer " + token,
            "Content-Type": "application/json",
        },
        method="POST",
    );
    try {
        with build_opener(Stay()).open(asked, timeout=CALL_SECONDS) as got {
            return (200, got.read().decode(), 0.0);
        }
    } except HTTPError as e {
        held = str(e.headers.get("Retry-After") or "");
        return (e.code, "", float(held) if held.isdigit() else 0.0);
    } except (OSError, ValueError) {
        return (0, "", 0.0);
    }
}

impl Line.call(path: str, body: dict[str, any]) -> Answer {
    text = json.dumps({"attempt": self.attempt, **body});
    got = await asyncio.to_thread(
        post_text, self.base.rstrip("/") + path, self.token, text
    );
    if got[0] != 200 {
        return Answer(status=got[0], hold=got[2]);
    }
    try {
        said: any = json.loads(got[1]);
        return Answer(status=200, said=said if isinstance(said, dict) else {});
    } except ValueError {
        return Answer(status=0);
    }
}

impl Line.slow_down(answer: Answer) {
    heard = "nothing" if answer.status == 0 else str(answer.status);
    print("bridge: Flowline answered " + heard, file=sys.stderr, flush=True);
    if answer.status in [400, 401, 409] {
        self.gone = str(answer.status);
        self.news.set();
        self.nudge.set();
    } elif answer.status == 413 {
        self.most = max(1, self.most // 2);
        self.pause = 0.0;
    } elif answer.status == 429 and answer.hold > 0 {
        self.pause = answer.hold;
    } else {
        self.pause = min(WAIT_MOST, max(SYNC_SECONDS, self.pause * 2));
    }
}

impl Line.heard(said: dict[str, any], relay: Relay) {
    asked = said.get("prompt");
    n = asked.get("n") if isinstance(asked, dict) else None;
    text = asked.get("text") if isinstance(asked, dict) else None;
    if isinstance(n, int)
        and not isinstance(n, bool)
        and n > self.took
        and isinstance(text, str)
    {
        self.took = n;
        self.prompts.append({"n": n, "text": text});
        self.nudge.set();
    }
    halt = said.get("halt");
    if isinstance(halt, int) and not isinstance(halt, bool) and halt > self.halt {
        self.halt = halt;
        self.nudge.set();
    }
    told = said.get("answer");
    if isinstance(told, dict)
        and self.ask
        and told.get("ref") == self.ask.get("ref")
        and isinstance(told.get("option"), str)
    {
        self.answer = told["option"];
    }
    came = said.get("repo_token");
    token = came.get("token") if isinstance(came, dict) else None;
    if isinstance(token, str) and token {
        self.git_token = token;
        self.git_since = time.monotonic();
        if token not in relay.secrets {
            relay.secrets.append(token);
        }
        print(
            "bridge: a fresh token for the repository came", file=sys.stderr, flush=True
        );
    }
    if said.get("cancel") == True {
        self.cancelled = True;
        self.news.set();
        self.nudge.set();
    }
}

impl Line.sync(relay: Relay) -> bool {
    going = relay.batch(self.most);
    body = {
        "events": going,
        "usage": relay.usage,
        "took": self.took,
        "ready": self.ready,
    };
    if self.ask {
        body["ask"] = self.ask;
    }
    if self.git_token
        and self.fresh_after > 0
        and time.monotonic() - self.git_since >= self.fresh_after
    {
        body["fresh_token"] = True;
    }
    answer = await self.call("/agent-runs/sync", body);
    if answer.status != 200 {
        self.slow_down(answer);
        return False;
    }
    relay.stored(int(answer.said.get("stored") or 0));
    self.pause = 0.0 if len(going) == self.most else SYNC_SECONDS;
    self.heard(answer.said, relay);
    return True;
}

impl Line.next_prompt(seconds: float) -> dict[str, any] | None {
    until = time.monotonic() + seconds;
    while not self.gone and not self.cancelled {
        if self.prompts {
            return self.prompts.pop(0);
        }
        left = until - time.monotonic();
        if left <= 0 {
            return None;
        }
        self.nudge.clear();
        try {
            await asyncio.wait_for(self.nudge.wait(), left);
        } except TimeoutError {}
    }
    return None;
}

impl Line.hurry {
    self.poke.set();
}

impl Line.keep(relay: Relay) {
    while not self.gone {
        self.poke.clear();
        await self.sync(relay);
        if not self.poke.is_set() {
            try {
                await asyncio.wait_for(self.poke.wait(), self.pause);
            } except TimeoutError {}
        }
    }
}

impl Line.finish(relay: Relay, result: dict[str, any], seconds: float) -> bool {
    until = time.monotonic() + seconds;
    relay.end_words();
    while not self.gone and time.monotonic() < until {
        passed = False;
        if relay.waiting {
            passed = await self.sync(relay);
        } else {
            answer = await self.call("/agent-runs/result", result);
            if answer.status == 200 {
                return True;
            }
            self.slow_down(answer);
        }
        if not passed and not self.gone {
            await asyncio.sleep(self.pause);
        }
    }
    return False;
}
