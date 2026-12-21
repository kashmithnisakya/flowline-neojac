impl refusal(error: str, message: str) -> dict[str, any] {
    return {"ok": False, "error": error, "message": message};
}

impl provider_info(key: str) -> dict[str, any] {
    for item in AI_PROVIDERS {
        if item["key"] == key {
            return item;
        }
    }
    return {};
}

impl secrets_ready -> bool {
    return bool(os.environ.get("FLOWLINE_SECRETS_KEY", "").strip());
}

impl sealer -> any {
    raw = os.environ.get("FLOWLINE_SECRETS_KEY", "").strip();
    if not raw {
        return None;
    }
    return Fernet(base64.urlsafe_b64encode(hashlib.sha256(raw.encode()).digest()));
}

impl seal(text: str) -> str {
    box = sealer();
    return box.encrypt(text.encode()).decode() if box else "";
}

impl unseal(token: str) -> str {
    box = sealer();
    if not box or not token {
        return "";
    }
    try {
        return box.decrypt(token.encode()).decode();
    } except Exception {
        return "";
    }
}

impl is_connected(p: AiProvider) -> bool {
    return bool(p.key_last);
}

impl key_problem(provider: str, secret: str) -> dict[str, any] {
    if not provider_info(provider) {
        return refusal("unknown_provider", "There is no provider called that.");
    }
    if not secrets_ready() {
        return refusal(
            "no_secrets",
            "This server cannot store keys yet. Ask whoever runs it to set FLOWLINE_SECRETS_KEY.",
        );
    }
    if not secret {
        return refusal("no_key", "Paste your API key first.");
    }
    if len(secret) < KEY_MIN or len(secret) > KEY_MAX {
        return refusal("bad_key", "That does not look like an API key.");
    }
    return {};
}

impl keep_key(box: AiProviders, provider: str, secret: str) {
    found = [box --> [?:AiProvider, key == provider]];
    row: AiProvider | None = found[0] if found else None;
    if row is None {
        row = box ++> AiProvider(key=provider);
    }
    row.secret = seal(secret);
    row.key_last = secret[-4:];
    row.tested_at = "";
    row.refused_at = "";
    row.updated_at = now_iso();
}

impl rows_by_key(holder: Root) -> dict[str, AiProvider] {
    out: dict[str, AiProvider] = {};
    for box in [holder --> [?:AiProviders]] {
        for p in [box --> [?:AiProvider]] {
            out[p.key] = p;
        }
    }
    return out;
}

impl read_keys(holder: Root) -> AiKeys {
    rows = rows_by_key(holder);
    boxes = [holder --> [?:AiProviders]];
    box = boxes[0] if boxes else None;
    shown: list[ProviderView] = [];
    models: list[list[str]] = [];
    for info in AI_PROVIDERS {
        p = rows.get(info["key"]);
        on = p is not None and is_connected(p);
        shown.append(
            ProviderView(
                key=info["key"],
                name=info["name"],
                connected=on,
                key_last=p.key_last if p else "",
                tested_at=p.tested_at if p else "",
                refused_at=p.refused_at if p else "",
            ),
        );
        if on and p is not None {
            for m in info["models"] {
                models.append([info["key"] + ":" + m, info["name"] + " / " + m]);
            }
        }
    }
    return AiKeys(
        providers=shown,
        models=models,
        default_model=box.default_model if box else "",
        daily_tokens=box.daily_tokens if box else 500000,
        tokens_today=int(box.day_tokens.get(today_iso(), 0)) if box else 0,
        secrets_ready=secrets_ready(),
        sandbox_ready=sandbox_host() != "",
    );
}

impl provider_credentials(holder: Root, model: str) -> dict[str, any] {
    if ":" not in model {
        return {"ok": False, "error": "This agent has no model chosen."};
    }
    pk = model.split(":", 1)[0];
    name = model.split(":", 1)[1];
    info = provider_info(pk);
    row = rows_by_key(holder).get(pk);
    if not info or row is None or not is_connected(row) {
        return {"ok": False, "error": "No Anthropic key is saved. Add it on the Agents page."};
    }
    wanted = info["models"];
    if name not in wanted {
        return {"ok": False, "error": "That model is not offered by its provider here."};
    }
    secret = unseal(row.secret);
    if not secret {
        return {"ok": False, "error": "The saved key cannot be opened. Replace it in Settings."};
    }
    return {"ok": True, "api_key": secret};
}

impl key_refused(holder: Root, model: str) -> str {
    pk = model.split(":", 1)[0];
    row = rows_by_key(holder).get(pk);
    if row is None or not row.refused_at {
        return "";
    }
    return provider_info(pk).get("name", "The provider") + " refused the key";
}

impl note_refused(holder: Root, model: str, error: str, began: str) {
    if error != SIGN_IN_FAILED {
        return;
    }
    row = rows_by_key(holder).get(model.split(":", 1)[0]);
    if row is not None and row.updated_at <= began {
        row.refused_at = now_iso();
    }
}

impl tokens_today(holder: Root) -> int {
    for box in [holder --> [?:AiProviders]] {
        return int(box.day_tokens.get(today_iso(), 0));
    }
    return 0;
}

impl tokens_left(holder: Root) -> bool {
    for box in [holder --> [?:AiProviders]] {
        return int(box.day_tokens.get(today_iso(), 0)) < box.daily_tokens;
    }
    return True;
}

impl note_tokens(holder: Root, count: int) {
    if count <= 0 {
        return;
    }
    box = ai_providers_box(holder);
    day = today_iso();
    box.day_tokens = {day: int(box.day_tokens.get(day, 0)) + count};
}

impl ListAiKeys.start with Root entry {
    report read_keys(here);
}

impl SaveProviderKey.start with Root entry {
    problem = key_problem(self.provider, self.api_key.strip());
    if problem {
        report problem;
        disengage;
    }
    visit ai_providers_box(here);
}

impl SaveProviderKey.save with AiProviders entry {
    keep_key(here, self.provider, self.api_key.strip());
    report {"ok": True};
    disengage;
}

impl StartAgents.start with Root entry {
    held = rows_by_key(here).get(self.provider);
    kept = held is not None and is_connected(held) and bool(provider_info(self.provider));
    problem: dict[str, any] = {};
    if self.api_key.strip() or not kept {
        problem = key_problem(self.provider, self.api_key.strip());
    }
    if not problem and not sandbox_host() {
        problem = refusal("no_sandbox", "This server is not set up to run agents.");
    }
    if problem {
        report problem;
        disengage;
    }
    visit ai_providers_box(here);
}

impl StartAgents.begin with AiProviders entry {
    runs = agent_runs_box(root);
    if not agents_started(root) {
        runs.enabled_at = now_iso();
    }
    if self.api_key.strip() {
        keep_key(here, self.provider, self.api_key.strip());
    }
    runs.enabled = True;
    runs.told_always_on = True;
    report {"ok": True, "enabled": True, "enabled_at": runs.enabled_at};
    disengage;
}

impl RemoveProviderKey.start with Root entry {
    visit [here --> [?:AiProviders]] else {
        report {"ok": True};
    }
}

impl RemoveProviderKey.remove with AiProviders entry {
    for row in [here --> [?:AiProvider, key == self.provider]] {
        del row;
    }
    if here.default_model.startswith(self.provider + ":") {
        here.default_model = "";
    }
    left = [
        p
        for p in rows_by_key(root).values()
        if p.key != self.provider and is_connected(p) and provider_info(p.key)
    ];
    if not left {
        for runs in [root --> [?:AgentRuns]] {
            runs.enabled = False;
        }
    }
    report {"ok": True};
    disengage;
}

impl TestProvider.start with Root entry {
    info = provider_info(self.provider);
    row = rows_by_key(here).get(self.provider);
    if not info or row is None or not is_connected(row) {
        report refusal("no_key", "Save a key first.");
        disengage;
    }
    secret = unseal(row.secret);
    if not secret {
        report refusal("unreadable", "The saved key cannot be opened. Save it again.");
        disengage;
    }
    base = str(info["base"]);
    headers = {"x-api-key": secret, "anthropic-version": "2023-06-01"};
    try {
        got = requests.get(
            base.rstrip("/") + "/models",
            headers=headers,
            timeout=TEST_SECONDS,
            allow_redirects=False,
        );
        if got.status_code == 200 {
            row.tested_at = now_iso();
            row.refused_at = "";
            report {"ok": True};
        } elif got.status_code in [401, 403] {
            if got.status_code == 401 {
                row.refused_at = now_iso();
            }
            report refusal("refused", "The provider refused that key.");
        } else {
            report refusal(
                "unexpected", "The provider answered with status " + str(got.status_code) + "."
            );
        }
    } except Exception as e {
        log.warning("provider test failed: " + type(e).__name__);
        report refusal("unreachable", "Could not reach the provider.");
    }
}

impl SaveAiLimits.start with Root entry {
    if self.daily_tokens < TOKENS_MIN or self.daily_tokens > TOKENS_MAX {
        report refusal(
            "bad_budget",
            "Use a budget between " + str(TOKENS_MIN) + " and " + str(TOKENS_MAX) + " tokens.",
        );
        disengage;
    }
    if self.default_model {
        offered = [m[0] for m in read_keys(here).models];
        if self.default_model not in offered {
            report refusal("bad_model", "That model has no key yet.");
            disengage;
        }
    }
    visit ai_providers_box(here);
}

impl SaveAiLimits.save with AiProviders entry {
    here.default_model = self.default_model;
    here.daily_tokens = self.daily_tokens;
    report {"ok": True};
    disengage;
}
