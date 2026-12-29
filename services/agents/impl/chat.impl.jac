impl chat_problem(holder: Root) -> dict[str, any] {
    if not sandbox_host() {
        return refusal(
            "no_sandbox", "This server runs no coding agents, so it has no chat."
        );
    }
    if not has_key(holder, ROLE_AGENT_MODEL) {
        return refusal(
            "no_key",
            "The chat runs on Claude and needs an Anthropic key. Add one in Settings, "
            "AI.",
        );
    }
    refused = key_trouble(holder, ROLE_AGENT_MODEL);
    if refused {
        return refusal("key_refused", refused + ". Replace it in Settings, AI.");
    }
    if not tokens_left(holder) {
        return refusal("no_tokens", "The daily token budget is used up.");
    }
    return {};
}

impl text_problem(text: str) -> dict[str, any] {
    if not text {
        return refusal("empty", "Write a message first.");
    }
    if len(text) > RUN_LIMITS["chat_chars"] {
        return refusal(
            "too_long",
            "Keep a message to " + str(RUN_LIMITS["chat_chars"]) + " characters.",
        );
    }
    return {};
}

impl add_ask(holder: Root, chat: ChatSession, text: str) {
    stamp = now_iso();
    n = len(chat.asks) + 1;
    chat.asks = chat.asks + [ChatAsk(n=n, text=text, at=stamp, after=chat.seq)];
    if not chat.title {
        chat.title = text.splitlines()[0][:CHAT_TITLE_CHARS];
    }
    chat.last_at = stamp;
    if chat.status == "idle" {
        chat.status = "queued";
    }
    note_queued(jid(holder), stamp, CHAT);
}

impl chat_repo(holder: Root, project_id: str) -> str {
    p = resolve(project_id) if project_id else None;
    if not isinstance(p, Project) or not owned(holder, p) {
        return "";
    }
    project: Project = p;
    named = repo_of_project(project);
    if named {
        return named;
    }
    names = sorted([r.full_name for r in [project ->:HasRepo:-> [?:Repo]]]);
    return names[0] if names else "";
}

impl close_asks(chat: ChatSession, upto: int, why: str) {
    if upto <= chat.answered {
        return;
    }
    for a in chat.asks {
        if chat.answered < a.n <= upto {
            a.end = why;
        }
    }
    chat.asks = list(chat.asks);
    chat.answered = upto;
    chat.taken = max(chat.taken, upto);
}

impl chat_memory(chat: ChatSession) -> str {
    said = [e for e in events_of(chat, 0) if e.kind == "message"];
    lines: list[str] = [];
    done = [a for a in chat.asks if a.n <= chat.answered];
    for (i, a) in enumerate(done) {
        until = done[i + 1].after if i + 1 < len(done) else chat.seq;
        lines.append("The person: " + a.text);
        answer = "".join([e.body for e in said if a.after < e.seq <= until]).strip();
        lines.append("You: " + (answer or a.end or "(no answer)"));
    }
    return "\n\n".join(lines)[-CHAT_MEMORY_CHARS:];
}

impl chat_preface(holder: Root, chat: ChatSession) -> str {
    parts = [CHAT_RULES];
    if chat.repo {
        parts.append(
            "You are in a checkout of "
                + chat.repo
                + ", the current folder. If it has an AGENTS.md or a CLAUDE.md, read "
                    "it before "
                + "you answer about the code.",
        );
    }
    p = resolve(chat.project_id) if chat.project_id else None;
    if isinstance(p, Project) and owned(holder, p) {
        parts.append(
            "The person is looking at the project " + p.name + " (id " + jid(p) + ")."
        );
    }
    memory = chat_memory(chat);
    if memory {
        parts.append("# The conversation so far\n\n" + memory);
    }
    parts.append("# The message\n\n");
    return "\n\n".join(parts);
}

impl claim_chat(holder: Root, chat: ChatSession, now: str) -> dict[str, any] {
    problem = chat_problem(holder);
    setup = runner_setup(holder, CHAT_RUNNER, ROLE_AGENT_MODEL) if not problem else {};
    why = str(problem.get("message") or setup.get("error") or "");
    if why {
        chat.status = "idle";
        close_asks(chat, len(chat.asks), why);
        return {};
    }
    preface = chat_preface(holder, chat);
    chat.status = "running";
    chat.ready = False;
    chat.attempts = chat.attempts + 1;
    chat.started_at = now;
    chat.lease_until = stamp_after(LEASE);
    chat.cancel = False;
    chat.result = RunResult();
    chat.taken = chat.answered;
    (chat.tokens_in, chat.tokens_out, chat.cost_usd) = (0, 0, 0.0);
    (chat.agent, chat.model) = (CHAT_RUNNER, ROLE_AGENT_MODEL);
    repo: dict[str, any] = {};
    if chat.repo {
        repo = {
            "full_name": chat.repo,
            "clone_url": GITHUB_WEB + "/" + chat.repo + ".git",
            "clone_token": "",
            "base": "",
            "branch": "flowline/chat-"
                + hashlib.sha256(jid(chat).encode()).hexdigest()[:8]
                + "-"
                + str(chat.attempts),
        };
    }
    return {
        "run": jid(chat),
        "attempt": chat.attempts,
        "seq": chat.seq,
        "flowline": own_address(),
        "tokens": make_run_tokens(
            jid(chat),
            jid(holder),
            stamp_after(CHAT_LIFE_SECONDS + TOKEN_SECONDS),
            CHAT_TOKEN_SCOPES,
        ),
        "repo": repo,
        "agent": setup,
        "prompt": "",
        "chat": {
            "took": chat.answered,
            "preface": preface,
            "idle_minutes": idle_seconds() / 60,
        },
        "limits": {
            "minutes": CHAT_LIFE_SECONDS / 60,
            "turn_minutes": RUN_LIMITS["minutes"],
            "ask_minutes": RUN_LIMITS["ask_minutes"],
            "diff_bytes": RUN_LIMITS["diff_bytes"],
            "events": EVENTS_CAP,
        },
    };
}

impl start_chat(name: str, job_text: str, ask_text: str) {
    job: dict[str, any] = json.loads(job_text);
    ask: dict[str, any] = json.loads(ask_text);
    if ask {
        got = repo_token(int(ask["installation"]), str(ask["repo"]), False);
        if got["ok"] {
            job["repo"]["clone_token"] = got["token"];
        }
    }
    up = "";
    try {
        up = start_sandbox(job);
    } except Exception as e {
        log().warning("chat sandbox " + name + " raised " + type(e).__name__);
    }
    with CHAT_STARTS as held {
        held.starting[name] = "up" if up else "down";
    }
}

impl chat_said(name: str) -> str {
    said = "";
    with CHAT_STARTS as held {
        said = held.starting.get(name, "");
    }
    return said;
}

impl end_chat(holder: Root, chat: ChatSession, why: str) {
    void_run_tokens(jid(chat));
    note_tokens(holder, chat.tokens_in + chat.tokens_out);
    (chat.tokens_in, chat.tokens_out) = (0, 0);
    (chat.status, chat.ready, chat.lease_until, chat.cancel) = (
        "idle",
        False,
        "",
        False,
    );
    if why {
        close_asks(chat, len(chat.asks), why);
    } elif chat.taken > chat.answered {
        close_asks(chat, chat.taken, LOST);
    }
    if len(chat.asks) > chat.answered {
        chat.status = "queued";
    }
    log().info(
        "chat workspace="
            + jid(holder)
            + " chat="
            + jid(chat)
            + " attempt="
            + str(chat.attempts)
            + " ended="
            + (chat.result.stop or "lost"),
    );
}

impl idle_seconds -> int {
    said = os.environ.get("FLOWLINE_CHAT_IDLE_SECONDS", "");
    if said.isdigit() and int(said) > 0 {
        return int(said);
    }
    return RUN_LIMITS["chat_idle_minutes"] * 60;
}

impl chat_idle(chat: ChatSession) -> bool {
    if chat.answered < len(chat.asks) {
        return False;
    }
    late = idle_seconds() + CHAT_LATE_SECONDS;
    return minutes_since(chat.last_at) * 60 > late;
}

impl watch_chat(holder: Root, chat: ChatSession, now: str) -> bool {
    said = chat_said(sandbox_name(jid(chat), chat.attempts));
    if said == "asked" {
        return False;
    }
    if chat.result.stop {
        note_refused(holder, chat.model, chat.result.error, chat.started_at);
        end_chat(holder, chat, chat.result.error);
        return True;
    }
    if said == "down" {
        end_chat(holder, chat, "The agent could not be started.");
        return True;
    }
    if said == "up" {
        chat.started_at = now;
        chat.lease_until = stamp_after(LEASE);
        return True;
    }
    if time.monotonic() - UP_SINCE < LEASE {
        return False;
    }
    if chat.lease_until < now {
        end_chat(holder, chat, "The agent stopped answering.");
        return True;
    }
    if chat_idle(chat)
        or minutes_since(chat.started_at) * 60 > CHAT_LIFE_SECONDS + CHAT_LATE_SECONDS
    {
        end_chat(holder, chat, "");
        return True;
    }
    return False;
}

impl tend_chats(holder: Root, free: dict[str, int]) {
    now = stamp_after(0);
    live: list[ChatSession] = [];
    waiting: list[ChatSession] = [];
    for box in [holder --> [?:AgentRuns]] {
        live.extend([box --> [?:ChatSession, status == "running"]]);
        waiting.extend([box --> [?:ChatSession, status == "queued"]]);
    }
    if not live and not waiting {
        drop_queued(jid(holder), CHAT);
        commit();
        return;
    }
    moved = False;
    heard: list[str] = [];
    over: list[str] = [];
    jobs: dict[str, dict[str, any]] = {};
    asks: dict[str, dict[str, any]] = {};
    for chat in live {
        name = sandbox_name(jid(chat), chat.attempts);
        if watch_chat(holder, chat, now) {
            moved = True;
            heard.append(name);
        }
        still_waiting = [c for c in waiting if c.status == "queued"];
        if chat.status == "running"
            and still_waiting
            and chat.answered >= len(chat.asks)
            and chat_said(name) != "asked"
        {
            end_chat(holder, chat, "");
            moved = True;
        }
        if chat.status != "running" {
            over.append(name);
        }
    }
    up = len([c for c in live if c.status == "running"]);
    room = RUN_LIMITS["chat_sandboxes"] - up;
    due = [c for c in waiting if c.status == "queued"] + [
        c
        for c in live
        if c.status == "queued"
    ];
    due.sort(key=lambda (c: ChatSession) { c.last_at + jid(c) });
    if os.environ.get("FLOWLINE_AGENTS_PAUSED") == "1" {
        due = [];
    }
    if due and room > 0 {
        room = min(room, server_room(free));
    }
    for chat in due {
        if len(jobs) >= room {
            break;
        }
        job = claim_chat(holder, chat, now);
        moved = True;
        if job {
            jobs[sandbox_name(jid(chat), chat.attempts)] = job;
            asks[sandbox_name(jid(chat), chat.attempts)] = token_ask(
                holder, chat.repo, False
            );
        }
    }
    if not moved {
        return;
    }
    if jobs {
        free["left"] = server_room(free) - len(jobs);
        note_served(jid(holder), CHAT, now);
    }
    commit();
    with CHAT_STARTS as held {
        for name in heard {
            held.starting.pop(name, None);
        }
        for name in jobs {
            held.starting[name] = "asked";
        }
    }
    for name in over {
        threading.Thread(
            target=stop_sandbox, args=(name,), name="sandbox", daemon=True
        ).start();
    }
    for name in jobs {
        threading.Thread(
            target=start_chat,
            args=(name, json.dumps(jobs[name]), json.dumps(asks[name])),
            name="sandbox",
            daemon=True,
        ).start();
    }
}

impl forget_old_chats(box: AgentRuns) {
    for c in chats_of(box)[RUN_LIMITS["chats"]:] {
        if c.status != "running" {
            void_run_tokens(jid(c));
            for e in [c --> [?:RunEvent]] {
                del e;
            }
            del c;
        }
    }
}

impl run_chats {
    free: dict[str, int] = {};
    for root_jid in queued_workspaces(WORKSPACES_AT_ONCE, CHAT) {
        try {
            holder = workspace_root(root_jid);
            if holder is None {
                drop_queued(root_jid, CHAT);
                commit();
            } else {
                tend_chats(holder, free);
            }
        } except StoreConflict as e {
            log().info("chats: " + root_jid + " waits a tick: " + str(e));
        } except Exception as e {
            log().warning(
                "chats: " + root_jid + " raised " + type(e).__name__ + ": " + str(e)
            );
        }
    }
}

impl StartChat.start with Root entry {
    problem = text_problem(self.text.strip()) or chat_problem(here);
    if problem {
        report problem;
        disengage;
    }
    visit agent_runs_box(here);
}

impl StartChat.make with AgentRuns entry {
    p = resolve(self.project_id) if self.project_id else None;
    project = jid(p) if isinstance(p, Project) and owned(root, p) else "";
    repo = chat_repo(root, project) if self.with_repo else "";
    if self.with_repo and not repo {
        report refusal("no_repo", "This project has no repository to read.");
        disengage;
    }
    stamp = now_iso();
    chat = here ++> ChatSession(
        project_id=project, repo=repo, created_at=stamp, last_at=stamp
    );
    add_ask(root, chat, self.text.strip());
    forget_old_chats(here);
    report {"ok": True, "chat": encode(chat_view(chat))};
}

impl ListChats.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report [];
    }
}

impl ListChats.gather with AgentRuns entry {
    report encode([chat_line(c) for c in chats_of(here) if c.asks]);
}

impl find_chat.locate with Root entry {
    target = resolve(self.chat_id);
    if isinstance(target, ChatSession) and owned(here, target) {
        chosen: ChatSession = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown chat.");
    }
}

impl SendChat.send with ChatSession entry {
    text = self.text.strip();
    problem = text_problem(text);
    if not problem and here.answered < len(here.asks) {
        problem = refusal("busy", "The agent is still answering. Stop it first.");
    }
    problem = problem or chat_problem(root);
    if problem {
        report problem;
        disengage;
    }
    add_ask(root, here, text);
    report {"ok": True, "chat": encode(chat_view(here))};
    disengage;
}

impl StopChat.halt with ChatSession entry {
    asked = len(here.asks);
    if here.answered < asked {
        here.halt = asked;
        if here.status != "running" or here.taken < asked {
            close_asks(here, asked, "Stopped.");
            if here.status == "queued" {
                here.status = "idle";
            }
        }
        here.last_at = now_iso();
    }
    report {"ok": True, "chat": encode(chat_view(here))};
    disengage;
}

impl ListChatEvents.read with ChatSession entry {
    (_, size, _, _) = page_bounds(1, self.page_size, EVENTS_PAGE, EVENTS_PAGE_MAX);
    found = events_of(here, self.after);
    rows = [run_event_view(e) for e in found[:size]];
    report encode(
        ChatPage(
            chat=chat_view(here),
            rows=rows,
            last_seq=rows[-1].seq if rows else self.after,
            has_more=len(found) > size,
        ),
    );
    disengage;
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.chat");
}
