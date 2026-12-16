impl Stay.redirect_request(
    req: Request, fp: any, code: int, msg: str, headers: any, newurl: str
) -> Request | None {
    return None;
}

impl Line.call(path: str, body: dict[str, any]) -> Answer {
    asked = Request(
        self.base.rstrip("/") + path,
        data=json.dumps({"attempt": self.attempt, **body}).encode(),
        headers={"Authorization": "Bearer " + self.token, "Content-Type": "application/json"},
        method="POST",
    );
    try {
        with build_opener(Stay()).open(asked, timeout=CALL_SECONDS) as got {
            said: any = json.loads(got.read().decode());
            return Answer(status=200, said=said if isinstance(said, dict) else {});
        }
    } except HTTPError as e {
        held = str(e.headers.get("Retry-After") or "");
        return Answer(status=e.code, hold=float(held) if held.isdigit() else 0.0);
    } except (OSError, ValueError) {
        return Answer(status=0);
    }
}

impl Line.slow_down(answer: Answer) {
    heard = "nothing" if answer.status == 0 else str(answer.status);
    print("bridge: Flowline answered " + heard, file=sys.stderr, flush=True);
    if answer.status in [400, 401, 409] {
        self.gone = str(answer.status);
        self.news.set();
    } elif answer.status == 413 {
        self.most = max(1, self.most // 2);
        self.pause = 0.0;
    } elif answer.status == 429 and answer.hold > 0 {
        self.pause = answer.hold;
    } else {
        self.pause = min(WAIT_MOST, max(SYNC_SECONDS, self.pause * 2));
    }
}

impl Line.sync(relay: Relay) -> bool {
    going = relay.batch(self.most);
    body = {"events": going, "usage": relay.usage};
    answer = await asyncio.to_thread(self.call, "/agent-runs/sync", body);
    if answer.status != 200 {
        self.slow_down(answer);
        return False;
    }
    relay.stored(int(answer.said.get("stored") or 0));
    self.pause = 0.0 if len(going) == self.most else SYNC_SECONDS;
    if answer.said.get("cancel") == True {
        self.cancelled = True;
        self.news.set();
    }
    return True;
}

impl Line.keep(relay: Relay) {
    while not self.gone {
        await self.sync(relay);
        await asyncio.sleep(self.pause);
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
            answer = await asyncio.to_thread(self.call, "/agent-runs/result", result);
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
