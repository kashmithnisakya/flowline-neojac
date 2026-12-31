import hashlib;
import shutil;
import subprocess;
import tempfile;
import time;

glob KEY: str = "sk-model-key-1234",
     STAND_IN: str = "sk-ant-flowline-",
     CODEX: dict[str, any] = {
         "command": [
             "python3",
             os.path.abspath("tests/smoke/fake_agent.py"),
             "codex-acp",
         ],
         "env": {},
         "sign_in": {"method": "api-key", "key": KEY},
         "ask_mode": "agent-full-access",
     };

glob BOT: str = "flowline-app[bot]",
     BOT_MAIL: str = "41+flowline-app[bot]@users.noreply.github.com",
     APPLY: dict[str, any] = {"edit": True, "mode": "apply"},
     PUSHING: dict[str, any] = {
         "push": True,
         "author": {"name": BOT, "email": BOT_MAIL},
         "message": "Add a multiply function",
     };

obj Desk {
    has refuse: list[int] = [],
        cancel_after: int = 0,
        taken: list[dict[str, any]] = [],
        results: list[dict[str, any]] = [],
        bearers: set[str] = set(),
        syncs: int = 0,
        stored: int = 0,
        prompts: list[dict[str, any]] = [],
        halt: int = 0,
        halt_taken: int = 0,
        ready: bool = False,
        answer: str = "",
        answer_ref: str = "",
        answer_after: float = 0.0,
        answers: dict[str, str] = {},
        asks: list[dict[str, any]] = [],
        seen_at: float = 0.0,
        fresh: str = "",
        fresh_asks: int = 0,
        model_keys: list[str] = [],
        model_heads: list[str] = [];

    def told(said: dict[str, any]) -> dict[str, any] | None {
        ask = said.get("ask");
        if not isinstance(ask, dict) {
            return None;
        }
        if not self.asks or self.asks[-1]["ref"] != ask["ref"] {
            self.asks.append(ask);
            self.seen_at = time.monotonic();
        }
        option = self.answers.get(str(ask["ref"]), self.answer);
        if not option or time.monotonic() - self.seen_at < self.answer_after {
            return None;
        }
        return {"ref": self.answer_ref or ask["ref"], "option": option};
    }

    def offer(said: dict[str, any]) -> dict[str, any] {
        took = int(said.get("took") or 0);
        self.ready = self.ready or said.get("ready") == True;
        if self.halt_taken and took >= self.halt_taken {
            self.halt = max(self.halt, self.halt_taken);
        }
        waiting = [p for p in self.prompts if p["n"] > max(took, self.halt)];
        return {"prompt": waiting[0] if waiting else None, "halt": self.halt};
    }

    def reply(path: str, said: dict[str, any]) -> tuple[int, dict[str, any]] {
        if path == "/agent-runs/result" {
            self.results.append(said);
            return (200, {"ok": True});
        }
        self.syncs += 1;
        for e in said["events"] {
            if e["seq"] > self.stored {
                self.taken.append(e);
                self.stored = e["seq"];
            }
        }
        over = self.cancel_after > 0 and self.syncs >= self.cancel_after;
        came: dict[str, any] | None = None;
        if said.get("fresh_token") == True {
            self.fresh_asks += 1;
            came = {"token": self.fresh, "expires_at": ""} if self.fresh else None;
        }
        answer = {
            "ok": True,
            "stored": self.stored,
            "cancel": over,
            "answer": self.told(said),
            "repo_token": came,
        };
        return (200, {**answer, **self.offer(said)});
    }

    async def serve(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
        head = (await reader.readuntil(b"\r\n\r\n")).decode();
        size = 0;
        to_model = head.split(" ")[1].startswith("/v1/");
        key = "";
        for row in head.split("\r\n") {
            if row.lower().startswith("content-length:") {
                size = int(row.split(":")[1]);
            }
            if row.lower().startswith("authorization:") and not to_model {
                self.bearers.add(row.split(" ")[-1]);
            }
            if row.lower().startswith("x-api-key:") {
                key = row.split(":", 1)[1].strip();
            }
        }
        said: dict[str, any] = json.loads((await reader.readexactly(size)).decode());
        status = self.refuse.pop(0) if self.refuse and not to_model else 0;
        body = "{}";
        if to_model {
            self.model_keys.append(key);
            self.model_heads.append(head);
            refused = not key or "refused" in key;
            (status, body) = (401, "{}") if refused else (200, "{\"id\": \"msg_1\"}");
        }
        if not status {
            (status, answer) = self.reply(head.split(" ")[1], said);
            body = json.dumps(answer);
        }
        writer.write(
            (
                f"HTTP/1.1 {status} X\r\n"
                f"Retry-After: 1\r\n"
                f"Content-Length: {len(body)}\r\n"
                + "Connection: close\r\n\r\n"
                + body
            ).encode(),
        );
        await writer.drain();
        writer.close();
    }

    def words(kind: str, field: str) -> list[str] {
        return [str(e[field]) for e in self.taken if e["kind"] == kind and field in e];
    }
}

obj Trial {
    has desk: Desk,
        code: int,
        edited: str,
        config: str,
        shown: str,
        took: float,
        pushed: str = "",
        leaked: bool = False;
}

def lent(key: str = KEY) -> dict[str, any] {
    door: dict[str, any] = {
        "key": key,
        "to": "",
        "header": "x-api-key",
        "key_env": "ANTHROPIC_API_KEY",
        "base_env": "ANTHROPIC_BASE_URL",
    };
    return {"env": {}, "lend": door};
}

def sh(folder: str, script: str) -> str {
    done = subprocess.run(
        ["sh", "-ec", script], cwd=folder, capture_output=True, text=True
    );
    assert done.returncode == 0, str(done.stderr);
    return str(done.stdout);
}

def text_of(path: str) -> str {
    if not os.path.exists(path) {
        return "";
    }
    with open(path) as f {
        return f.read();
    }
}

def origin(folder: str) -> str {
    sh(
        folder,
        "mkdir origin && cd origin && git init -q -b trunk && printf 'a\\n' > calc.py"
            + " && printf 'r\\n' > README.md && git add . && git -c user.name=t -c "
                "user.email=t@t.invalid"
            + " commit -q -m start",
    );
    return "file://" + folder + "/origin";
}

def pushed_to(folder: str) -> str {
    return sh(
        folder + "/origin",
        "git rev-parse -q --verify refs/heads/flowline/task-1 >/dev/null || exit 0;"
            + " git log -1 --format='%H|%an|%ae|%s' refs/heads/flowline/task-1;"
            + " git show refs/heads/flowline/task-1:calc.py",
    );
}

def holds(folder: str, secret: str) -> bool {
    for (place, folders, names) in os.walk(folder) {
        for name in names {
            path = os.path.join(place, name);
            if not os.path.islink(path) and secret.encode() in open(path, "rb").read() {
                return True;
            }
        }
    }
    return False;
}

async def play(
    prompt: str,
    desk: Desk,
    agent: dict[str, any] = {},
    repo: dict[str, any] = {},
    minutes: float = 1.0,
    chat: dict[str, any] = {},
    policy: dict[str, any] = {},
    ask_minutes: float = 0.01,
    setup: str = "",
    limits: dict[str, any] = {},
) -> Trial {
    folder = os.path.realpath(tempfile.mkdtemp());
    server = await asyncio.start_server(desk.serve, "127.0.0.1", 0);
    try {
        os.mkdir(folder + "/work");
        url = origin(folder);
        if setup {
            sh(folder + "/origin", setup);
        }
        job: dict[str, any] = {
            "run": "r",
            "attempt": 2,
            "seq": 10,
            "flowline": "http://127.0.0.1:" + str(server.sockets[0].getsockname()[1]),
            "tokens": {"bridge": "flr_bridge_token", "agent": "flr_agent_token"},
            "repo": {
                "full_name": "org/repo",
                "clone_url": url,
                "clone_token": "",
                "base": "",
                "branch": "flowline/task-1",
                **repo,
            },
            "agent": {
                "key": "fake",
                "command": ["python3", os.path.abspath("tests/smoke/fake_agent.py")],
                "env": {"ANTHROPIC_API_KEY": KEY},
                "ask_mode": "default",
                **agent,
            },
            "prompt": prompt,
            "limits": {"minutes": minutes, "ask_minutes": ask_minutes, **limits},
        };
        lend: dict[str, any] = job["agent"].get("lend") or {};
        if lend and not lend.get("to") {
            lend["to"] = str(job["flowline"]) + "/v1";
        }
        if policy {
            job["policy"] = policy;
        }
        if chat {
            job["chat"] = chat;
            job["tokens"] = {"bridge": "flr_bridge_token", "chat": "flr_chat_token"};
            if not chat.get("cloned") {
                job["repo"] = {"proxy_key": chat["proxy_key"]}
                    if chat.get("proxy_key")
                    else {};
            }
        }
        began = time.monotonic();
        code = await made_run(job, folder + "/work", folder + "/kept.git", "").go();
        took = time.monotonic() - began;
        return Trial(
            desk=desk,
            code=code,
            edited=text_of(folder + "/work/calc.py"),
            config=text_of(folder + "/kept.git/config"),
            shown=json.dumps([desk.taken, desk.results]),
            took=took,
            pushed=pushed_to(folder),
            leaked=holds(folder, str(repo.get("clone_token") or KEY)),
        );
    } finally {
        server.close();
        shutil.rmtree(folder);
    }
}

test "a plan and two reads reach Flowline in order, then the result" {
    t = asyncio.run(play("scenario: plan-and-read", Desk()));
    desk = t.desk;
    assert t.code == 0;
    assert desk.taken[0]["kind"] == "notice" and desk.taken[0]["seq"] == 11;
    assert desk.taken[0]["title"].startswith("Cloned org/repo at trunk, commit ");
    assert [e["seq"] for e in desk.taken] == list(range(11, 11 + len(desk.taken)));
    assert desk.words("step", "path") == ["README.md", "calc.py"];
    assert desk.words("step", "status")[-1] == "completed";
    assert "completed" in desk.words("plan", "body")[-1];
    assert desk.words("message", "body")[-1] == "Add a multiply function to calc.py.";
    assert len(desk.results) == 1;
    done = desk.results[0];
    assert (done["attempt"], done["stop"], done["changed"], done["files"])
        == (2, "end_turn", False, 0);
    assert done["summary"] == "Add a multiply function to calc.py.";
    assert done["usage"]["cost"] == {"amount": 0.05, "currency": "USD"};
    assert (done["usage"]["tokens_in"], done["usage"]["tokens_out"]) == (4310, 20);
    assert done["error"] == "";
    assert desk.bearers == {"flr_bridge_token"};
}

test "an ask to edit is refused, and nothing changes" {
    t = asyncio.run(play("scenario: ask-to-edit", Desk()));
    assert t.code == 0 and t.edited == "a\n";
    assert t.desk.words("step", "status")[-1] == "failed";
    assert t.desk.words("step", "title")[-1] == "Edit calc.py";
    assert t.desk.words("step", "body") == ["Refused: this run may only read."];
    assert t.desk.results[0]["changed"] == False;
    assert t.desk.results[0]["summary"] == "I was not allowed to edit calc.py.";
}

test "an edit run makes the change it was allowed, and says which ones it was refused" {
    t = asyncio.run(
        play("scenario: ask-to-edit", Desk(), policy={"edit": True, "mode": "apply"})
    );
    assert t.edited == "a\nedited\n" and t.desk.words("step", "body") == [];
    assert (t.desk.results[0]["changed"], t.desk.results[0]["files"]) == (True, 1);
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), policy={"edit": True}));
    assert t.edited == "a\n";
    assert t.desk.words("step", "body") == ["Refused: nobody answered in time."];
    t = asyncio.run(
        play(
            "scenario: ask-to-edit-git", Desk(), policy={"edit": True, "mode": "apply"}
        ),
    );
    assert t.desk.words("step", "body") == [
        "Refused: nothing under .git is the agent's.",
    ];
    assert t.desk.words("step", "status")[-1] == "failed";
}

test "an edit in suggest mode goes to a person, with its diff and the agent's once "
    "options" {
    desk = Desk(answer="allow-once");
    t = asyncio.run(play("scenario: ask-to-edit", desk, policy={"edit": True}));
    assert len(desk.asks) == 1, str(desk.asks);
    ask = desk.asks[0];
    assert (ask["ref"], ask["tool"], ask["title"])
        == ("call_1", "edit", "Edit calc.py");
    assert ask["body"] == "--- calc.py\n+++ calc.py\n-a\n+a\n+edited", ask["body"];
    assert ask["options"] == [
        {"id": "allow-once", "name": "Yes", "kind": "allow_once"},
        {"id": "reject", "name": "No", "kind": "reject_once"},
    ];
    assert t.edited == "a\nedited\n";
    assert desk.words("step", "body") == ["Allowed: a person said yes."];
    assert (desk.results[0]["changed"], desk.results[0]["files"]) == (True, 1);
}

test "a person's no keeps the edit out, and an answer to another ask is not taken" {
    t = asyncio.run(
        play("scenario: ask-to-edit", Desk(answer="reject"), policy={"edit": True})
    );
    assert t.edited == "a\n"
        and t.desk.words("step", "body") == ["Refused: a person said no."];
    stray = Desk(answer="allow-once", answer_ref="call_9");
    t = asyncio.run(play("scenario: ask-to-edit", stray, policy={"edit": True}));
    assert t.edited == "a\n"
        and stray.words("step", "body") == ["Refused: nobody answered in time."];
}

test "a wait for a person does not count against the run's time" {
    desk = Desk(answer="allow-once", answer_after=4.0);
    t = asyncio.run(
        play(
            "scenario: ask-to-edit",
            desk,
            policy={"edit": True},
            minutes=0.05,
            ask_minutes=1.0,
        ),
    );
    assert t.took > 4.0 and desk.results[0]["stop"] == "end_turn", t.shown;
    assert t.edited == "a\nedited\n";
}

test "a cancel while the agent waits answers its ask, and ends the run" {
    desk = Desk(cancel_after=3);
    t = asyncio.run(
        play("scenario: ask-to-edit", desk, policy={"edit": True}, ask_minutes=1.0)
    );
    assert len(desk.asks) == 1 and t.edited == "a\n", t.shown;
    assert desk.results[0]["stop"] == "cancelled" and t.took < 30.0, t.shown;
}

test "two asks at once go to a person one after the other" {
    desk = Desk(answer="allow-once");
    t = asyncio.run(play("scenario: ask-twice", desk, policy={"edit": True}));
    assert [a["ref"] for a in desk.asks] == ["call_1", "call_2"], str(desk.asks);
    assert t.edited == "a\nedited\n" and desk.results[0]["files"] == 2, t.shown;
    assert desk.words("step", "body") == ["Allowed: a person said yes."] * 2;
}

test "a chat never edits, whatever its job says" {
    desk = Desk(prompts=[{"n": 1, "text": "scenario: ask-to-edit"}]);
    chat = {"took": 0, "idle_minutes": 0.02, "cloned": True};
    t = asyncio.run(play("", desk, chat=chat, policy={"edit": True, "mode": "apply"}));
    assert t.edited == "a\n"
        and desk.words("step", "body") == ["Refused: this run may only read."];
}

test "a change made without asking is reported from git" {
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), agent={"ask_mode": ""}));
    assert t.edited == "a\nedited\n";
    assert (t.desk.results[0]["changed"], t.desk.results[0]["files"]) == (True, 1);
}

test "an edit run in apply mode commits its change and pushes its own branch" {
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), policy=APPLY, repo=PUSHING));
    done = t.desk.results[0];
    assert t.code == 0 and done["stop"] == "end_turn" and done["error"] == "", t.shown;
    assert (done["push"], done["branch"], done["base"])
        == ("pushed", "flowline/task-1", "trunk");
    assert (done["changed"], done["files"]) == (True, 1);
    rows = t.pushed.split("\n");
    assert rows[0]
        == "|".join([done["head_sha"], BOT, BOT_MAIL, "Add a multiply function"]);
    assert rows[1:3] == ["a", "edited"], t.pushed;
    assert t.desk.words("notice", "title")[-1]
        == "Pushed 1 changed file to flowline/task-1, commit " + done["head_sha"][:7];
    assert t.desk.asks == [];
}

test "in suggest mode the push waits for a person, who sees the whole change" {
    desk = Desk(answer="allow-once", answers={"push": "push"});
    t = asyncio.run(
        play("scenario: ask-to-edit", desk, policy={"edit": True}, repo=PUSHING)
    );
    assert [a["ref"] for a in desk.asks] == ["call_1", "push"], str(desk.asks);
    held = desk.asks[1];
    assert held["tool"] == "push";
    assert held["title"]
        == "Push 1 changed file to flowline/task-1 and open a pull request";
    assert held["body"]
        == "--- calc.py\n+++ calc.py\n@@ -1 +1,2 @@\n a\n+edited", held["body"];
    assert [o["id"] for o in held["options"]] == ["push", "keep"];
    assert desk.results[0]["push"] == "pushed" and t.pushed, t.shown;
}

test "a person's no to the push keeps the branch at home" {
    desk = Desk(answer="allow-once", answers={"push": "keep"});
    t = asyncio.run(
        play("scenario: ask-to-edit", desk, policy={"edit": True}, repo=PUSHING)
    );
    done = desk.results[0];
    assert done["push"] == "declined"
        and "branch" not in done
        and t.pushed == "", t.shown;
    assert (done["changed"], done["files"], done["error"]) == (True, 1, "");
    assert desk.words("notice", "title")[-1]
        == "A person said no to the push. Nothing left the sandbox.";
}

test "a push git refuses fails with git's reason, and nothing else is pushed" {
    taken = "git checkout -q -b flowline/task-1 && printf 'z\\n' > calc.py"
        + " && git -c user.name=t -c user.email=t@t.invalid commit -qam other && git "
            "checkout -q trunk";
    t = asyncio.run(
        play("scenario: ask-to-edit", Desk(), policy=APPLY, repo=PUSHING, setup=taken)
    );
    done = t.desk.results[0];
    assert done["push"] == "failed" and done["stop"] == "end_turn", t.shown;
    assert done["error"].startswith(
        "The push was refused: ! [rejected]"
    ), done["error"];
    assert t.pushed.split("\n")[1] == "z", t.pushed;
}

test "a run that may not push, or changed nothing, pushes nothing" {
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), policy=APPLY));
    assert t.edited == "a\nedited\n"
        and t.pushed == ""
        and "push" not in t.desk.results[0];
    t = asyncio.run(
        play("scenario: plan-and-read", Desk(), policy=APPLY, repo=PUSHING)
    );
    assert t.pushed == "" and "push" not in t.desk.results[0] and t.desk.asks == [];
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), repo=PUSHING));
    assert t.pushed == "" and t.desk.results[0]["changed"] == False;
}

test "a change that holds a secret of the run's is never pushed" {
    t = asyncio.run(play("scenario: write-key", Desk(), policy=APPLY, repo=PUSHING));
    done = t.desk.results[0];
    assert done["push"] == "failed"
        and done["error"] == HOLDS_SECRET
        and t.pushed == "", t.shown;
}

test "a binary file that holds a secret of the run's is never pushed" {
    t = asyncio.run(
        play("scenario: write-key-binary", Desk(), policy=APPLY, repo=PUSHING)
    );
    done = t.desk.results[0];
    assert done["push"] == "failed"
        and done["error"] == HOLDS_SECRET
        and t.pushed == "", t.shown;
}

test "the push's ask says how big a binary file is" {
    desk = Desk(answers={"push": "keep"});
    t = asyncio.run(
        play("scenario: write-binary", desk, policy={"edit": True}, repo=PUSHING)
    );
    held = [a for a in desk.asks if a["ref"] == "push"];
    assert held
        and held[0]["body"] == "--- logo.bin\n+++ logo.bin\n(a binary file, 3 KB)", str(
        desk.asks
    );
    assert desk.results[0]["push"] == "declined" and t.pushed == "", t.shown;
}

test "the push's token reaches git alone, and no file or text that leaves" {
    given = {**PUSHING, "clone_token": "ghs_push_token_1234"};
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), policy=APPLY, repo=given));
    assert t.desk.results[0]["push"] == "pushed" and t.pushed, t.shown;
    assert not t.leaked and "ghs_push_token_1234" not in t.shown;
}

test "a pull request's run works on its head, and is told how to see its change" {
    head = "git checkout -q -b feature && printf 'pr\\n' > calc.py"
        + " && git -c user.name=t -c user.email=t@t.invalid commit -qam change"
        + " && git update-ref refs/pull/7/head HEAD && git checkout -q trunk && git "
            "branch -qD feature";
    t = asyncio.run(
        play("scenario: tell-prompt", Desk(), repo={"pr_number": 7}, setup=head)
    );
    assert t.edited == "pr\n", t.shown;
    assert t.desk.words("notice", "title")[0].startswith(
        "Cloned org/repo at pull request #7's head, commit "
    ), t.shown;
    told = t.desk.words("message", "body")[-1];
    assert "The checkout is pull request #7's head" in told;
    assert "`git diff trunk...HEAD` shows the pull request's change." in told;
    t = asyncio.run(play("scenario: plan-and-read", Desk(), repo={"pr_number": 8}));
    assert t.desk.results[0]["error"].startswith(
        "The repository could not be cloned: pull request #8 could not be fetched"
    ), t.shown;
}

test "a run ends before its prompt when the agent has no such mode" {
    t = asyncio.run(play("scenario: ask-to-edit", Desk(), agent={"ask_mode": "nope"}));
    assert t.code == 0 and t.edited == "a\n";
    assert t.desk.results[0]["stop"] == "failed";
    assert "session/set_mode" in t.desk.results[0]["error"];
    assert t.desk.words("step", "ref") == [];
}

test "an agent that leaves its mode is ended" {
    t = asyncio.run(play("scenario: leave-mode", Desk()));
    assert t.desk.results[0]["stop"] == "failed";
    assert "left the mode" in t.desk.results[0]["error"];
}

test "the time limit cancels the prompt" {
    t = asyncio.run(play("scenario: never-finish", Desk(), minutes=0.05));
    assert t.code == 0 and t.took < 8.0;
    assert t.desk.results[0]["stop"] == "time_limit";
    assert t.desk.results[0]["error"] == "Stopped at its time limit of 0.05 minutes.";
    assert t.desk.words("notice", "title")[-1] == t.desk.results[0]["error"];
}

test "the step limit cancels the prompt, and each tool call counts once" {
    t = asyncio.run(play("scenario: many-steps", Desk(), limits={"steps": 5}));
    assert t.code == 0 and t.took < 8.0;
    assert t.desk.results[0]["stop"] == "step_limit";
    assert t.desk.results[0]["error"] == "Stopped at its step limit of 5 steps.";
    assert t.desk.words("notice", "title")[-1] == t.desk.results[0]["error"];
    assert t.desk.results[0]["usage"]["steps"] >= 6;
    assert len({e["ref"] for e in t.desk.taken if e["kind"] == "step"})
        == t.desk.results[0]["usage"]["steps"];
}

test "a cost heard during the turn is held to its limit" {
    t = asyncio.run(play("scenario: cost-climbs", Desk(), limits={"cost_cents": 5}));
    assert t.desk.results[0]["stop"] == "cost_limit" and t.took < 8.0;
    assert t.desk.results[0]["error"] == "Stopped at its cost limit of $0.05.";
    assert t.desk.results[0]["usage"]["cost"]["amount"] >= 0.05;
}

test "an agent that stops itself at its budget is told as the cost limit" {
    meta: dict[str, any] = {"claudeCode": {"options": {"maxBudgetUsd": 0.25}}};
    said: dict[str, any] = {"session_meta": meta};
    t = asyncio.run(
        play("scenario: over-budget", Desk(), said, limits={"cost_cents": 25})
    );
    assert t.desk.results[0]["stop"] == "cost_limit";
    assert t.desk.results[0]["error"] == "Stopped at its cost limit of $0.25.";
    t = asyncio.run(play("scenario: over-budget", Desk(), said));
    assert t.desk.results[0]["stop"] == "failed"
        and "budget" in t.desk.results[0]["error"];
}

test "Codex, which tells no cost, is held by its steps" {
    t = asyncio.run(
        play(
            "scenario: many-steps", Desk(), CODEX, limits={"steps": 3, "cost_cents": 1}
        ),
    );
    assert t.desk.results[0]["stop"] == "step_limit";
    assert "cost" not in t.desk.results[0]["usage"];
}

test "the job's events limit is the one the run keeps to" {
    t = asyncio.run(
        play("scenario: many-steps", Desk(), limits={"steps": 40, "events": 12})
    );
    titles = [str(e.get("title") or "") for e in t.desk.taken];
    cut = titles.index("Too many steps to show. The rest is left out.");
    assert cut == 12 and t.desk.results[0]["stop"] == "step_limit";
    assert all([e["kind"] == "notice" for e in t.desk.taken[cut:]]);
}

test "an agent that does not stop is killed" {
    t = asyncio.run(play("scenario: ignore-cancel", Desk(), minutes=0.05));
    assert t.code == 0 and CANCEL_SECONDS < t.took < CANCEL_SECONDS + 8.0;
    assert t.desk.results[0]["stop"] == "time_limit";
}

test "a cancel from Flowline ends the run" {
    t = asyncio.run(play("scenario: never-finish", Desk(cancel_after=2)));
    assert t.code == 0 and t.took < 10.0;
    assert (t.desk.results[0]["stop"], t.desk.results[0]["error"]) == ("cancelled", "");
}

test "a run that Flowline closed ends with no result" {
    for status in [400, 401, 409] {
        t = asyncio.run(play("scenario: never-finish", Desk(refuse=[status])));
        assert t.code == 1 and t.desk.results == [] and t.took < 5.0;
    }
}

test "a Flowline that is down or busy loses nothing" {
    t = asyncio.run(play("scenario: plan-and-read", Desk(refuse=[500, 429, 502])));
    assert t.code == 0;
    assert [e["seq"] for e in t.desk.taken] == list(range(11, 11 + len(t.desk.taken)));
    assert len(t.desk.results) == 1;
}

test "a missing key and an agent that dies are told apart" {
    t = asyncio.run(play("scenario: plan-and-read", Desk(), agent={"env": {}}));
    assert t.desk.results[0]["stop"] == "failed";
    assert t.desk.results[0]["error"]
        == "The coding agent could not sign in. Check the model key.";
    t = asyncio.run(play("scenario: die", Desk()));
    assert t.desk.results[0]["error"] == "The coding agent stopped by itself.";
    t = asyncio.run(play("x", Desk(), agent={"command": ["no-such-agent"]}));
    assert t.desk.results[0]["error"].startswith(
        "The coding agent could not be started"
    );
}

test "an agent that signs in over the protocol gets its key there, and nowhere else" {
    t = asyncio.run(play("scenario: tell-secrets", Desk(), CODEX));
    assert t.desk.results[0]["error"] == "" and "The key is [hidden]" in t.shown;
    assert KEY not in t.shown;
    t = asyncio.run(play("scenario: tell-surroundings", Desk(), CODEX));
    seen: dict[str, any] = json.loads(t.desk.results[0]["summary"]);
    assert (seen["agent"], seen["mode"]) == ("codex", "agent-full-access");
    assert not [name for name in seen["env"] if "KEY" in name];
}

test "a sign-in that is missing or refused is the same trouble as a missing key" {
    said = "The coding agent could not sign in. Check the model key.";
    t = asyncio.run(play("scenario: plan-and-read", Desk(), {**CODEX, "sign_in": {}}));
    assert t.desk.results[0]["error"] == said;
    refused: dict[str, any] = {"method": "api-key", "key": "sk-refused-1234"};
    t = asyncio.run(
        play("scenario: plan-and-read", Desk(), {**CODEX, "sign_in": refused})
    );
    assert t.desk.results[0]["error"] == said and "sk-refused" not in t.shown;
}

test "the checkout is readable to the agent's group and writable to nobody but the "
    "bridge" {
    t = asyncio.run(play("scenario: tell-surroundings", Desk()));
    seen: dict[str, any] = json.loads(t.desk.results[0]["summary"]);
    assert [int(mode, 8) & 0o022 for mode in seen["work"]] == [0, 0];
    assert int(seen["work"][1], 8) & 0o040;
    assert [int(mode, 8) & 0o022 for mode in seen["git"]] == [0, 0];
    t = asyncio.run(play("scenario: tell-surroundings", Desk(), policy={"edit": True}));
    seen = json.loads(t.desk.results[0]["summary"]);
    assert [int(mode, 8) & 0o060 for mode in seen["work"]] == [0o060, 0o060];
    assert [int(mode, 8) & 0o022 for mode in seen["git"]] == [0, 0];
}

test "a repository that cannot be cloned is reported" {
    t = asyncio.run(play("x", Desk(), repo={"clone_url": "file:///nowhere/at/all"}));
    assert t.code == 0 and t.desk.results[0]["stop"] == "failed";
    assert t.desk.results[0]["error"].startswith(
        "The repository could not be cloned: "
    );
    marker = os.path.join(tempfile.mkdtemp(), "ran");
    t = asyncio.run(play("x", Desk(), repo={"clone_url": "ext::touch " + marker}));
    assert "could not be cloned" in t.desk.results[0]["error"]
        and not os.path.exists(marker);
}

test "the agent gets its key and its own token, and neither is sent on" {
    t = asyncio.run(play("scenario: tell-secrets", Desk()));
    assert KEY not in t.shown and "The key is [hidden]" in t.shown;
    t = asyncio.run(play("scenario: tell-surroundings", Desk()));
    seen: dict[str, any] = json.loads(t.desk.results[0]["summary"]);
    assert "ANTHROPIC_API_KEY" in seen["env"]
        and "FLOWLINE_CLONE_TOKEN" not in seen["env"];
    assert seen["mode"] == "default";
    assert seen["servers"][0]["url"].endswith("/mcp")
        and seen["servers"][0]["type"] == "http";
    assert seen["token"] == ["nekot_tnega_rlf reraeB"];
    assert "flr_bridge_token" not in t.shown and "flr_agent_token" not in t.shown;
}

test "a lent key reaches the model through the door, and the agent holds only a "
    "stand-in" {
    t = asyncio.run(play("scenario: tell-surroundings", Desk(), lent()));
    assert t.desk.results[0]["error"] == "";
    seen: dict[str, any] = json.loads(t.desk.results[0]["summary"]);
    assert "ANTHROPIC_API_KEY" in seen["env"]
        and seen["base"].startswith("http://127.0.0.1:");
    assert "NO_PROXY" in seen["env"] and seen["key"][1] == STAND_IN;
    assert seen["key"][0] != hashlib.sha256(KEY.encode()).hexdigest();
    assert t.desk.model_keys == [KEY];
    head = t.desk.model_heads[0].lower();
    assert "host: 127.0.0.1:" in head and "connection: close" in head;
    t = asyncio.run(play("scenario: tell-secrets", Desk(), lent()));
    assert "The key is [hidden]" in t.shown
        and STAND_IN not in t.shown
        and KEY not in t.shown;
}

test "a key the model refuses through the door is the same trouble as a missing key" {
    t = asyncio.run(play("scenario: plan-and-read", Desk(), lent("sk-refused-1234")));
    assert t.desk.results[0]["error"]
        == "The coding agent could not sign in. Check the model key.";
    assert "sk-refused" not in t.shown;
}

async def through_door(desk: Desk, heads: list[str]) -> list[str] {
    server = await asyncio.start_server(desk.serve, "127.0.0.1", 0);
    to = "http://127.0.0.1:" + str(server.sockets[0].getsockname()[1]) + "/v1";
    door = Door(to=to, key=KEY, header="x-api-key", stand_in=STAND_IN + "test");
    port = int((await door.open()).rsplit(":", 1)[1]);
    said: list[str] = [];
    try {
        for head in heads {
            (back, out) = await asyncio.open_connection("127.0.0.1", port);
            out.write((head + "\r\nContent-Length: 2\r\n\r\n{}").encode());
            said.append((await back.read()).split(b"\r\n")[0].decode());
            out.close();
        }
    } finally {
        door.close();
        server.close();
    }
    return said;
}

test "the door takes only its stand-in, only on the model's paths, and sends no other "
    "key on" {
    desk = Desk();
    mine = STAND_IN + "test";
    said = asyncio.run(
        through_door(
            desk,
            [
                "POST /v1/messages HTTP/1.1\r\nx-api-key: "
                    + mine
                    + "\r\nAuthorization: Bearer theirs",
                "POST /v1/messages HTTP/1.1\r\nx-api-key: sk-ant-theirs",
                "POST /v1/messages?beta=true HTTP/1.1\r\nAuthorization: Bearer " + mine,
                "GET /admin HTTP/1.1\r\nx-api-key: " + mine,
                "nonsense",
            ],
        ),
    );
    assert said[0] == "HTTP/1.1 200 X" and said[2] == "HTTP/1.1 200 X";
    assert said[1] == "HTTP/1.1 401 Unauthorized"
        and said[3] == "HTTP/1.1 403 Forbidden";
    assert said[4] == "HTTP/1.1 400 Bad Request";
    assert desk.model_keys == [KEY, KEY];
    assert not [
        h
        for h in desk.model_heads
        if "theirs" in h or mine in h or "uthorization" in h
    ];
}

test "a setting that is no secret reaches the agent and is not hidden" {
    plain: dict[str, any] = {"open_env": {"NAMED": "ANTHROPIC_API_KEY"}};
    t = asyncio.run(play("scenario: tell-surroundings", Desk(), plain));
    seen: dict[str, any] = json.loads(t.desk.results[0]["summary"]);
    assert "NAMED" in seen["env"] and "ANTHROPIC_API_KEY" in seen["env"];
}

test "what the job asks of the session goes out with it" {
    meta: dict[str, any] = {"claudeCode": {"options": {"settingSources": []}}};
    t = asyncio.run(
        play("scenario: tell-surroundings", Desk(), {"session_meta": meta})
    );
    assert json.loads(t.desk.results[0]["summary"])["meta"] == meta;
    t = asyncio.run(play("scenario: tell-surroundings", Desk()));
    assert json.loads(t.desk.results[0]["summary"])["meta"] is None;
}

test "a git config the agent plants is never run by the bridge" {
    t = asyncio.run(play("scenario: plant-config", Desk()));
    assert t.desk.results[0]["stop"] == "end_turn";
    assert (t.desk.results[0]["changed"], t.desk.results[0]["files"]) == (False, 0);
    assert "fsmonitor" not in t.config and "[remote" in t.config;
}

obj Guard {
    has given: list[str] = [];

    async def ask_for_it(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) {
        head = (await reader.readuntil(b"\r\n\r\n")).decode();
        for row in head.split("\r\n") {
            if row.lower().startswith("authorization:") {
                self.given.append(row);
            }
        }
        writer.write(
            b"HTTP/1.1 401 X\r\n"
            b"WWW-Authenticate: Basic realm=\"g\"\r\n"
            b"Content-Length: 0\r\n"
                + b"Connection: close\r\n\r\n",
        );
        await writer.drain();
        writer.close();
    }
}

async def knock(guard: Guard) -> Trial {
    server = await asyncio.start_server(guard.ask_for_it, "127.0.0.1", 0);
    port = str(server.sockets[0].getsockname()[1]);
    address = "http://127.0.0.1:" + port + "/org/repo.git";
    return await play(
        "x", Desk(), repo={"clone_url": address, "clone_token": "ghs_clone_token"}
    );
}

test "a clone token goes to the repository's own host, and is kept nowhere" {
    guard = Guard();
    t = asyncio.run(knock(guard));
    assert guard.given == [
        "Authorization: Basic eC1hY2Nlc3MtdG9rZW46Z2hzX2Nsb25lX3Rva2Vu",
    ];
    assert t.desk.results[0]["stop"] == "failed" and "ghs_clone_token" not in t.shown;
    t = asyncio.run(
        play("scenario: plan-and-read", Desk(), repo={"clone_token": "ghs_clone_token"})
    );
    assert t.desk.results[0]["stop"] == "end_turn";
    assert "[remote" in t.config
        and "ghs_clone_token" not in t.config
        and "helper" not in t.config;
}

test "a token past its age is asked for again, and one that is not is never" {
    young = {"clone_token": "ghs_clone_token", "fresh_seconds": 600};
    t = asyncio.run(play("scenario: plan-and-read", Desk(), repo=young));
    assert t.desk.results[0]["stop"] == "end_turn" and t.desk.fresh_asks == 0;
    t = asyncio.run(
        play("scenario: plan-and-read", Desk(), repo={"fresh_seconds": 0.01})
    );
    assert t.desk.fresh_asks == 0;
    old = {"clone_token": "ghs_clone_token", "fresh_seconds": 0.01};
    t = asyncio.run(
        play("scenario: plan-and-read", Desk(fresh="ghs_fresh_token"), repo=old)
    );
    assert t.desk.results[0]["stop"] == "end_turn" and t.desk.fresh_asks >= 1;
    assert "ghs_fresh_token" not in t.shown and "ghs_clone_token" not in t.shown;
}

test "a fresh token is kept for git and hidden from then on" {
    line = Line(
        base="http://127.0.0.1:9",
        token="t",
        attempt=1,
        git_token="ghs_old_token",
        fresh_after=1.0,
    );
    relay = Relay(seq=0, folder="/");
    line.heard({"repo_token": None}, relay);
    assert line.git_token == "ghs_old_token" and relay.secrets == [];
    line.heard({"repo_token": {"token": "ghs_fresh_token", "expires_at": ""}}, relay);
    assert line.git_token == "ghs_fresh_token" and line.git_since > 0;
    assert relay.hide("it is ghs_fresh_token here") == "it is [hidden] here";
}

test "a chat answers two messages in one session, the rules before the first only" {
    desk = Desk(
        prompts=[
            {"n": 1, "text": "scenario: tell-prompt"},
            {"n": 2, "text": "scenario: count"},
        ],
    );
    t = asyncio.run(
        play("", desk, chat={"took": 0, "preface": "Rules. ", "idle_minutes": 0.02})
    );
    assert t.code == 0 and desk.ready;
    said = desk.words("message", "body");
    assert said == ["Rules. scenario: tell-prompt", "Prompt 2 of this session."];
    assert desk.words("turn", "ref") == ["1", "2"];
    assert desk.words("turn", "status") == ["end_turn", "end_turn"];
    assert desk.words("notice", "title") == [];
    assert desk.results[0]["stop"] == "idle" and desk.results[0]["error"] == "";
    assert desk.results[0]["usage"]["tokens_in"] == 2 * 4310;
}

test "a chat with no repository clones nothing, though its job holds a proxy key" {
    desk = Desk(prompts=[{"n": 1, "text": "scenario: tell-prompt"}]);
    chat = {"took": 0, "idle_minutes": 0.02, "proxy_key": "proxy-key-of-this-sandbox"};
    t = asyncio.run(play("", desk, chat=chat));
    assert t.code == 0 and desk.results[0]["error"] == "", t.shown;
    assert desk.words("message", "body") == ["scenario: tell-prompt"];
    assert desk.words("notice", "title") == [];
}

test "Stop cancels the answer, and the chat goes on" {
    desk = Desk(
        prompts=[
            {"n": 1, "text": "scenario: never-finish"},
            {"n": 2, "text": "scenario: count"},
        ],
        halt_taken=1,
    );
    t = asyncio.run(play("", desk, chat={"took": 0, "idle_minutes": 0.02}));
    assert desk.words("turn", "status") == ["cancelled", "end_turn"];
    assert desk.words("message", "body") == ["Prompt 2 of this session."];
    assert t.desk.results[0]["stop"] == "idle";
}

test "a chat takes no message it already answered, and clones when asked" {
    desk = Desk(prompts=[{"n": 1, "text": "x"}, {"n": 2, "text": "scenario: count"}]);
    t = asyncio.run(
        play("", desk, chat={"took": 1, "idle_minutes": 0.02, "cloned": True})
    );
    assert desk.words("notice", "title")[0].startswith("Cloned org/repo at trunk");
    assert desk.words("turn", "ref") == ["2"];
    assert desk.words("message", "body") == ["Prompt 1 of this session."];
}

test "a chat stops by itself when nobody writes, and a cancel ends it at once" {
    desk = Desk();
    t = asyncio.run(play("", desk, chat={"took": 0, "idle_minutes": 0.02}));
    assert t.code == 0 and t.took < 8.0 and desk.ready;
    assert desk.results[0]["stop"] == "idle";
    desk = Desk(cancel_after=2);
    t = asyncio.run(play("", desk, chat={"took": 0, "idle_minutes": 5}));
    assert t.took < 10.0 and desk.results[0]["stop"] == "cancelled";
}

test "a chat's agent gets the chat's token for Flowline's tools" {
    desk = Desk(prompts=[{"n": 1, "text": "scenario: tell-surroundings"}]);
    t = asyncio.run(play("", desk, chat={"took": 0, "idle_minutes": 0.02}));
    seen: dict[str, any] = json.loads(desk.words("message", "body")[0]);
    assert seen["token"] == ["nekot_tahc_rlf reraeB"];
    assert "flr_chat_token" not in t.shown;
}
