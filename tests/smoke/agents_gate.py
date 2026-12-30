#!/usr/bin/env python3
"""Smoke test for AI agents against a running server: that nothing starts them
but a key and a person (#222: no switch, and Start agents refuses with nothing
kept where the server has no sandbox host, as this one), the workspace's own
keys (a maker each for Claude and Codex, sealed, never reported), the agent each
role is given (#196: fixed role, steps and duty, an edit of the rest) and its
skill file (Flowline's text for the role until the workspace writes its own),
the one write that puts every role, or one, on another coding agent with its key
and model, a project's main repository, another workspace sees none of it, and
the run API refuses every caller without a run token. Coding runs are
acp_gate's. Reuses webhook_gate's helpers.
Usage: agents_gate.py [base_url] [stub_url]"""
import base64
import json
import os
import subprocess
import sys
import time

import webhook_gate as wg
from webhook_gate import check, walker, project, req

REPO = "ci-org/agents-repo"
SECRET = "sk-ant-gate-ABCDEF0123456789"
OPENAI = "sk-proj-gate-ZYXWVU9876543210"
SETTLED = ("done", "failed", "skipped", "cancelled")


def reports(name, body=None):
    return wg.spawn(name, body)[1]


def runs(task_id):
    rep = reports("ListRuns", {"task_id": task_id})
    return rep[0] if rep and isinstance(rep[0], list) else []


def flow_steps():
    rep = reports("GetFlowLine", {"with_counts": False})
    return {st["name"]: st for st in (rep[0] if rep and isinstance(rep[0], list) else [])}


def seeded_role(name):
    # A seeded role by name: Flowline makes the four, nothing adds one (#193).
    rep = reports("ListRoles")
    return next((r for r in (rep[0] if rep and isinstance(rep[0], list) else []) if r.get("name") == name), {})


def seeded():
    # The Software team line every workspace is given (#192), by step name.
    walker("SeedWorkspace")
    return flow_steps()


def ai_state(task_id):
    return walker("GetTask", {"task_id": task_id}).get("ai_state")


def task_log(task_id):
    pg = walker("ListLogEntries", {"from_date": "2020-01-01", "to_date": "2030-12-31",
                                   "task_id": task_id, "page_size": 100})
    return [r.get("activity", "") for r in pg.get("rows", [])]


def update(t, **changes):
    """UpdateTask overwrites every field, so a save carries the task's own."""
    body = {k: t.get(k, "") for k in ("title", "category", "priority", "status", "step_id",
                                      "due_date", "start_date", "notes", "issue_link",
                                      "pr_link", "review_due", "project_id")}
    body.update({"task_id": t["id"], "tags": t.get("tags", []), "estimate": t.get("estimate", 0.0)})
    body.update(changes)
    return walker("UpdateTask", body)


def move(task_id, step_id):
    return walker("MoveTask", {"task_id": task_id, "step_id": step_id})


def settle(task_id, want=1, timeout=90):
    """Wait for the task's newest `want` runs to finish."""
    deadline = time.time() + timeout
    rows = runs(task_id)
    while time.time() < deadline:
        rows = runs(task_id)
        if len(rows) >= want and all(r.get("status") in SETTLED for r in rows[:want]):
            return rows
        time.sleep(2)
    return rows


def stub(path, body):
    status, _ = req(wg.STUB, "POST", path, body, auth=False)
    return status == 200


def server_workers():
    # exojac serves an app from one process, with nothing above it to start it
    # again: FLOWLINE_GATE_RESTART names the command that starts the server
    # this gate was given, and acp_gate kills the server mid run with it.
    if not os.environ.get("FLOWLINE_GATE_RESTART"):
        return []
    port = wg.BASE.rsplit(":", 1)[-1].strip("/")
    found = subprocess.run(["lsof", "-ti", f"tcp:{port}", "-sTCP:LISTEN"], capture_output=True, text=True).stdout.split()
    return [int(p) for p in found]


def no_ai_lines(task_id):
    return [a for a in task_log(task_id) if " AI " in a or "AI code review" in a]


def served(module, name, body=None):
    """The status of a walker at a path the server may no longer declare."""
    return req(wg.BASE, "POST", f"/__jac/spawn/api/{module}/{name}", {"fields": body or {}})[0]


def start_suite():
    """Agents start with a key and a person, and until then a move queues nothing and logs nothing."""
    wg.login("agents")
    pid = project()
    line = seeded()
    bid, rid = line.get("Building", {}).get("id", ""), line.get("In review", {}).get("id", "")
    check("the two steps", bool(bid and rid), line)
    fresh = walker("GetAiSettings")
    check("a fresh workspace's agents have not started", fresh.get("enabled") is False
          and fresh.get("enabled_at") == "" and fresh.get("came_on") == [], fresh)
    made = walker("CreateTask", {"title": "Add rate limits", "project_id": pid, "step_id": bid})
    t = update(made, pr_link=f"https://github.com/{REPO}/pull/7")
    tid = t.get("id", "")
    check("a task on Building with a linked PR", t.get("pr_link", "").endswith("/pull/7"), t)
    move(tid, rid)
    check("until they start, a move queues nothing and logs no AI", runs(tid) == [] and no_ai_lines(tid) == [],
          task_log(tid))
    check("the two switches are gone", [served("services.agents.agents", "SetAiEnabled", {"enabled": True}),
                                        served("services.agents.crew", "SetAgentEnabled")] == [404, 404])
    refused = {
        "no key": walker("StartAgents"),
        "no key for the agent picked": walker("StartAgents", {"runner": "codex"}),
        "no such agent": walker("StartAgents", {"runner": "gemini", "api_key": SECRET}),
        "not a key": walker("StartAgents", {"api_key": "short"}),
        "no sandbox host": walker("StartAgents", {"runner": "codex", "api_key": OPENAI}),
    }
    check("Start agents needs a coding agent, its key and a server that can run it",
          {k: v.get("error") for k, v in refused.items()} == {
              "no key": "no_key", "no key for the agent picked": "no_key", "no such agent": "no_runner",
              "not a key": "bad_key", "no sandbox host": "no_sandbox"} and all(v.get("message") for v in refused.values()), refused)
    now, keys = walker("GetAiSettings"), walker("ListAiKeys")
    check("  and a refusal keeps nothing, not even the key", now == fresh
          and not any(p.get("connected") or p.get("key_last") for p in keys.get("providers", [])), (now, keys))
    _, saved, kept = wg.spawn("SaveProviderKey", {"provider": "anthropic", "api_key": SECRET})
    turned = wg.spawn("StartAgents", {"runner": "codex", "api_key": OPENAI})[2]
    check("no reply says a key back, kept or refused", saved == [{"ok": True}] and SECRET.encode() not in kept
          and b"no_sandbox" in turned and OPENAI.encode() not in turned, (kept[:200], turned[:200]))
    move(tid, bid)
    landed = move(tid, rid)
    check("a key saved on its own starts nothing", walker("GetAiSettings").get("enabled") is False
          and runs(tid) == [] and no_ai_lines(tid) == [] and landed.get("ai_state") == "", task_log(tid))
    check("the note about agents that came on is told once, and to nobody here",
          walker("SeenAlwaysOn").get("ok") is True and walker("GetAiSettings").get("came_on") == [])
    check("  and no step carries an AI mark", all(st.get("ai") == [] for st in flow_steps().values()), flow_steps())
    check("  and the AI page lists no run", walker("ListAgentRuns").get("rows") == [])
    held = walker("PauseAgents", {"paused": True})
    check("Pause all agents is kept on the workspace", held.get("paused") is True
          and walker("GetAiSettings").get("paused") is True, held)
    home = wg.TOKEN
    wg.login("agents-b")
    check("another workspace has neither its key nor a start", walker("GetAiSettings").get("enabled") is False
          and not any(p.get("connected") for p in walker("ListAiKeys").get("providers", [])))
    check("  nor the pause", walker("GetAiSettings").get("paused") is False)
    check("  and sees none of the task's runs", runs(tid) == [])
    wg.TOKEN = home
    check("  and resuming clears it", walker("PauseAgents", {"paused": False}).get("paused") is False
          and walker("GetAiSettings").get("paused") is False)


def agents():
    return (reports("ListAgents") or [[]])[0]


def agent_suite():
    """Each role that owns a step has its own agent, made by the seed: its role,
    steps and duty are fixed, its skill file and model are the workspace's to
    edit, and it runs on the workspace's own Anthropic key (no other provider
    takes one, and the key is never reported). Needs FLOWLINE_SECRETS_KEY on the
    server."""
    wg.login("agents-byok")
    project()
    line = seeded()
    owners = {st["owner"] for st in line.values() if st.get("owner") and st["owner"] != "anyone"}
    made = agents()
    check("agent: the seed made one agent for each role that owns a step, and none has a switch",
          sorted(a.get("name") for a in made) == sorted(owners)
          and all("enabled" not in a and a.get("for_role") is True for a in made), made)
    check("agent: a second read makes no more", [a.get("id") for a in agents()] == [a.get("id") for a in made])
    builder = next((a for a in made if line.get("Building", {}).get("id", "") in a.get("steps", [])), {})
    role = seeded_role(line.get("Building", {}).get("owner", ""))
    check("agent: Building's agent plays the step's owner, wakes there and implements",
          builder.get("role_id") == role.get("id") and builder.get("duties") == ["implement"]
          and builder.get("model") == "anthropic:claude-sonnet-5-5" and builder.get("runner") == "claude",
          builder)
    aid = builder.get("id", "")
    names = {st["id"]: name for name, st in line.items()}
    own = {a["name"]: a.get("prompt", "") for a in made}
    check("skill: each role starts on a text of its own, Flowline's, with a section for each of its steps",
          len(set(own.values())) == len(made) and all(a.get("prompt") == a.get("starting") for a in made)
          and all(f"## When a task lands on {names[s]}\n" in own[a["name"]] for a in made for s in a["steps"]), own)
    check("skill: and none of them says what a run cannot do yet", all(len(t) < 8000 and "pull request with" not in t
          and "{task" not in t for t in own.values()), own)
    keys = walker("ListAiKeys")
    check("agent: the server can seal a key", keys.get("secrets_ready") is True and keys.get("models") == [], keys)
    check("agent: the providers are the makers of the agents that run, and every role is on the first",
          [(p.get("key"), p.get("roles")) for p in keys.get("providers", [])]
          == [("anthropic", len(made)), ("openai", 0)], keys.get("providers"))
    for provider in ("google", "custom"):
        got = walker("SaveProviderKey", {"provider": provider, "api_key": SECRET})
        check(f"agent: a key for {provider} is refused", got.get("error") == "unknown_provider", got)

    edit = {"agent_id": aid, "role_id": builder.get("role_id", ""), "steps": builder.get("steps", []),
            "duties": ["implement"], "prompt": "Implement {task.title}.", "rules": "Keep it small.",
            "model": "anthropic:claude-haiku-5-5", "commands": ["make test"], "repo_id": ""}
    refused = {
        "no id": walker("SaveAgent", {**edit, "agent_id": ""}).get("error"),
        "another role": walker("SaveAgent", {**edit, "role_id": seeded_role("Architect").get("id", "x")}).get("error"),
        "other steps": walker("SaveAgent", {**edit, "steps": [line.get("In review", {}).get("id", "")]}).get("error"),
        "no duty": walker("SaveAgent", {**edit, "duties": []}).get("error"),
        "another maker's model": walker("SaveAgent", {**edit, "model": "openai:"}).get("error"),
        "another agent with no key": walker("SaveAgent", {**edit, "runner": "codex", "model": "openai:"}).get("error"),
        "no such agent": walker("SaveAgent", {**edit, "runner": "other"}).get("error"),
        "no default model": walker("SaveAgent", {**edit, "model": "anthropic:"}).get("error"),
        "a model not listed": walker("SaveAgent", {**edit, "model": "anthropic:claude-2"}).get("error"),
        "no model": walker("SaveAgent", {**edit, "model": ""}).get("error"),
        "two-line command": walker("SaveAgent", {**edit, "commands": ["make\ntest"]}).get("error"),
        "joined command": walker("SaveAgent", {**edit, "commands": ["make test && make lint"]}).get("error"),
    }
    check("agent: an edit cannot make an agent or change its role, steps or duty",
          refused == {"no id": "not_found", "another role": "fixed_by_role", "other steps": "fixed_by_role",
                      "no duty": "fixed_by_role", "another maker's model": "bad_model",
                      "another agent with no key": "no_key", "no such agent": "no_runner",
                      "no default model": "bad_model",
                      "a model not listed": "bad_model", "no model": "bad_model",
                      "two-line command": "bad_commands", "joined command": "bad_commands"}, refused)
    saved = walker("SaveAgent", {**edit, "name": "Renamed", "tools": ["read_pr"]}).get("agent") or {}
    joined = edit["prompt"] + "\n\n" + edit["rules"]
    check("agent: an edit keeps the skill file, the model and the commands, and nothing else",
          saved.get("prompt") == joined and saved.get("model") == edit["model"]
          and saved.get("commands") == ["make test"] and saved.get("name") == builder.get("name")
          and saved.get("tools") == builder.get("tools") and saved.get("runner") == "claude", saved)
    check("skill: rules sent on their own join the end of the file, and are kept once",
          "rules" not in saved and "canvas" not in saved
          and walker("SaveAgent", {**edit, "prompt": joined, "rules": ""}).get("agent", {}).get("prompt") == joined, saved)
    long = walker("SaveAgent", {**edit, "prompt": "x" * 8001, "rules": ""})
    check("skill: a file over 8,000 characters is refused, whole, with its length",
          long.get("error") == "too_long" and "8,001 characters" in long.get("message", "")
          and walker("SaveAgent", {**edit, "prompt": "x" * 7990}).get("error") == "too_long", long)
    kept = walker("SaveAgent", {**edit, "prompt": "x" * 8000, "rules": ""}).get("agent") or {}
    check("skill: one of 8,000 is kept", kept.get("prompt") == "x" * 8000, len(kept.get("prompt", "")))
    back = walker("SaveAgent", {**edit, "prompt": builder["starting"], "rules": ""}).get("agent") or {}
    check("skill: saving Flowline's version puts the role back on it", back.get("prompt") == builder["prompt"], back)
    blank = walker("SaveAgent", {**edit, "prompt": "  ", "rules": ""}).get("agent") or {}
    check("skill: an empty file is Flowline's version too, never nothing", blank.get("prompt") == builder["prompt"], blank)
    walker("SaveAgent", {**edit, "prompt": joined, "rules": ""})
    check("agent: the old ways to add or delete an agent, or draw its canvas, are gone",
          [req(wg.BASE, "POST", f"/__jac/spawn/api/services.agents.crew/{gone}", {"fields": {"agent_id": aid}})[0]
           for gone in ("DeleteAgent", "SaveAgentCanvas")] == [404, 404])
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": SECRET})
    seen = json.dumps([walker("ListAiKeys"), agents()])
    check("agent: the key is never reported, only its last four", SECRET not in seen and SECRET[-4:] in seen, seen[:200])
    check("agent: a saved key is not refused until Anthropic says so, and this server has no sandbox host",
          walker("ListAiKeys")["providers"][0].get("refused_at") == ""
          and walker("ListAiKeys").get("sandbox_ready") is False, walker("ListAiKeys"))
    refused = walker("StartAgents")
    check("agent: so they still cannot start", refused.get("error") == "no_sandbox"
          and walker("GetAiSettings").get("enabled") is False, refused)
    check("agent: and no step carries an AI mark", all(st.get("ai") == [] for st in flow_steps().values()))

    home = wg.TOKEN
    wg.login("agents-byok-b")
    project()
    seeded()
    theirs = agents()
    check("skill: another workspace's roles are on Flowline's version, whatever this one wrote",
          {a["name"]: a.get("prompt") for a in theirs} == own, [a.get("prompt", "")[:60] for a in theirs])
    check("agent: another workspace has agents of its own and none of these",
          len(theirs) == len(made) and not {a.get("id") for a in theirs} & {a.get("id") for a in made}
          and not any(p.get("connected") for p in walker("ListAiKeys").get("providers", [])))
    foreign = walker("SaveAgent", edit)
    check("agent: another workspace's SaveAgent is refused", foreign.get("error") == "not_found", foreign)
    walker("RemoveProviderKey", {"provider": "anthropic"})
    wg.TOKEN = home
    check("agent: and a key it removes is only its own", walker("ListAiKeys")["providers"][0].get("connected") is True)
    now = next((a for a in agents() if a.get("id") == aid), {})
    check("  and the agent is as it was", (now.get("model"), now.get("prompt")) == (edit["model"], joined), now)


def choose_suite():
    """Another coding agent for every role or for one: agent, model and key in one write, all or nothing (#222)."""
    wg.login("agents-choose")
    project()
    seeded()
    made = agents()
    one = next((a for a in made if a["name"] == "Architect"), {})

    def on():
        return {a["name"]: (a["runner"], a["model"]) for a in agents()}

    def makers():
        return {p["key"]: (p["connected"], p["roles"]) for p in walker("ListAiKeys").get("providers", [])}

    claude, codex = ("claude", "anthropic:claude-sonnet-5-5"), ("codex", "openai:")
    fresh = {a["name"]: claude for a in made}
    check("choose: every role starts on Claude", len(made) > 1 and on() == fresh
          and walker("GetAiSettings").get("runner") == "claude", on())
    refused = {
        "no key": walker("UseAgent", {"runner": "codex"}),
        "no such agent": walker("UseAgent", {"runner": "gemini", "api_key": OPENAI}),
        "another maker's model": walker("UseAgent", {"runner": "codex", "model": "anthropic:claude-haiku-5-5", "api_key": OPENAI}),
        "a model not listed": walker("UseAgent", {"runner": "codex", "model": "openai:gpt-4o-mini", "api_key": OPENAI}),
        "not a key": walker("UseAgent", {"runner": "codex", "api_key": "short"}),
        "not an agent": walker("UseAgent", {"runner": "codex", "api_key": OPENAI, "agent_id": one.get("role_id", "")}),
    }
    check("choose: a refusal names its reason", {k: v.get("error") for k, v in refused.items()} == {
        "no key": "no_key", "no such agent": "no_runner", "another maker's model": "bad_model",
        "a model not listed": "bad_model", "not a key": "bad_key", "not an agent": "not_found"}
        and all(v.get("message") for v in refused.values()), refused)
    check("  and keeps nothing, not even the key", on() == fresh and makers() == {
        "anthropic": (False, len(made)), "openai": (False, 0)}, (on(), makers()))

    walker("SaveAgent", {**{k: one[k] for k in ("role_id", "steps", "duties", "model")}, "agent_id": one["id"],
                         "prompt": "My own brief.", "rules": "", "commands": [], "repo_id": ""})
    _, rep, raw = wg.spawn("UseAgent", {"runner": "codex", "api_key": OPENAI, "agent_id": one["id"]})
    got = rep[0] if rep else {}
    check("choose: one role goes to Codex on its default model, and the others stay", got.get("ok") is True
          and got.get("roles") == 1 and on() == {**fresh, "Architect": codex}, (got, on()))
    turned = wg.spawn("UseAgent", {"runner": "codex", "model": "openai:gpt-4o-mini", "api_key": OPENAI})[2]
    check("  and neither that reply nor a refusal says the key back", OPENAI.encode() not in raw
          and b"bad_model" in turned and OPENAI.encode() not in turned, (raw[:200], turned[:200]))
    check("  its key is kept with it, and Claude is still what most roles run on", makers() == {
        "anthropic": (False, len(made) - 1), "openai": (True, 1)} and walker("GetAiSettings").get("runner") == "claude", makers())
    mine = next(a for a in agents() if a["name"] == "Architect")
    check("  and its skill file is as it was", mine["prompt"] == "My own brief.", mine)
    seen = json.dumps([walker("ListAiKeys"), agents(), got])
    check("  and the key is never reported, only its last four", OPENAI not in seen and OPENAI[-4:] in seen, seen[:200])
    got = walker("SaveAgent", {**{k: mine[k] for k in ("role_id", "steps", "duties", "prompt")}, "agent_id": one["id"],
                               "model": "openai:gpt-6.2-sol", "rules": "", "commands": [], "repo_id": ""})
    check("choose: a model of Codex's is saved for it with the agent left out", (got.get("agent") or {}).get("runner") == "codex"
          and on()["Architect"] == ("codex", "openai:gpt-6.2-sol"), got)
    got = walker("UseAgent", {"runner": "codex", "model": "openai:gpt-6-luna"})
    check("choose: every role goes to Codex in one write, on the key that is there", got.get("roles") == len(made)
          and on() == {n: ("codex", "openai:gpt-6-luna") for n in fresh}
          and walker("GetAiSettings").get("runner") == "codex", (got, on()))
    check("  and choosing starts nothing", walker("GetAiSettings").get("enabled") is False)
    check("chat: a server that runs no agents asks for no key", walker("GetWorkspace").get("chat_needs_key") is False
          and walker("ListAiKeys")["providers"][0]["connected"] is False)
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": SECRET})

    home, held = wg.TOKEN, on()
    wg.login("agents-choose-b")
    project()
    seeded()
    theirs = {a["id"]: (a["runner"], a["model"]) for a in agents()}
    got = walker("UseAgent", {"runner": "codex", "api_key": OPENAI, "agent_id": one["id"]})
    check("choose: another workspace cannot move this one's role", got.get("error") == "not_found"
          and not any(p["connected"] for p in walker("ListAiKeys")["providers"]), got)
    walker("UseAgent", {"runner": "codex", "api_key": OPENAI})
    check("  and moving its own", {a["id"] for a in agents() if a["runner"] == "codex"} == set(theirs))
    walker("UseAgent", {"runner": "claude", "api_key": SECRET})
    wg.TOKEN = home
    check("  leaves this one's as they were", on() == held, on())


def main_repo_suite():
    """A project's main repository: one of its own, set by its workspace only."""
    wg.login("agents-main")
    pid = project()
    ids = [walker("AddRepo", {"full_name": f"ci-org/main-{n}", "project_id": pid}).get("id", "") for n in "ab"]

    def main_of():
        return next((p.get("main_repo") for p in reports("ListProjects")[0] if wg_id(p) == pid), None)

    check("main repository: a project starts with none", all(ids) and main_of() == "", (ids, main_of()))
    got = walker("SetMainRepo", {"project_id": pid, "repo_id": ids[1]})
    check("main repository: it is set and read back", got.get("ok") is True and main_of() == ids[1], got)
    other = walker("SaveProject", {"name": "Another project"})
    got = walker("SetMainRepo", {"project_id": wg_id(other), "repo_id": ids[0]})
    check("main repository: another project's repository is refused", got.get("error") == "not_found", got)
    kept = walker("SaveProject", {"project_id": pid, "name": "Renamed project"})
    check("main repository: saving the project's name keeps it", wg_id(kept) == pid and main_of() == ids[1], kept)
    home = wg.TOKEN
    wg.login("agents-main-b")
    mine = project()
    got = [walker("SetMainRepo", {"project_id": pid, "repo_id": ids[0]}),
           walker("SetMainRepo", {"project_id": mine, "repo_id": ids[0]})]
    check("main repository: another workspace can neither set it nor use the repository",
          not any(g.get("ok") for g in got), got)
    wg.TOKEN = home
    check("  and it is as it was", main_of() == ids[1], main_of())


def wg_id(row):
    return row.get("id") or row.get("__jid") or ""


def run_api_suite():
    """The run API with no run token: nothing in the app hands one out, so only refusals are reachable."""
    made = walker("CreateAccessToken", {"name": "run api gate", "scope": "write"})
    check("run API: an access token to try it with", str(made.get("token", "")).startswith("flw_"), made)
    callers = {"no token": "", "an access token": made.get("token", ""), "a session's token": wg.TOKEN,
               "a made-up run token": "flr_" + "x" * 43}
    for path in ("/agent-runs/sync", "/agent-runs/result"):
        for who, token in callers.items():
            headers = {"Authorization": "Bearer " + token} if token else {}
            status, raw = req(wg.BASE, "POST", path, {"attempt": 1, "stop": "end_turn"}, headers, auth=False)
            check(f"run API: {path} refuses {who}", status == 401 and b"bad_token" in raw, (status, raw[:200]))
        status, raw = req(wg.BASE, "POST", path, {"pad": "x" * 1100000}, auth=False)
        check(f"run API: {path} refuses a body over 1 MiB", status == 413, (status, raw[:200]))


def main() -> int:
    if not check("server ready within timeout", wg.wait_ready()):
        return 2
    start_suite()
    agent_suite()
    choose_suite()
    main_repo_suite()
    run_api_suite()
    password = os.environ.get("GRAFANA_ADMIN_PASSWORD", "ci-grafana")
    auth = "Basic " + base64.b64encode(f"admin:{password}".encode()).decode()
    status, raw = req(wg.BASE, "GET", "/metrics", headers={"Authorization": auth}, auth=False)
    text = raw.decode(errors="replace")
    check("metrics: /metrics serves the AI run counters",
          status == 200 and "# TYPE flowline_ai_runs_total counter" in text
          and "# TYPE flowline_ai_run_seconds histogram" in text, (status, text[:200]))
    print("agents gate: " + ("PASS" if not wg.FAILS else f"FAIL ({len(wg.FAILS)})"))
    return 1 if wg.FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
