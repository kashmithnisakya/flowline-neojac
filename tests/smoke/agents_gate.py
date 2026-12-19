#!/usr/bin/env python3
"""Smoke test for AI agents against a running server: the AI switch, the
workspace's own Anthropic key (sealed, never reported, the only provider), an
agent's setup checks (the review tools are gone since #195, and a coding agent
needs a sandbox host), an agent that does not code marks no step and queues
nothing, another workspace sees none of it, and the run API refuses every
caller without a run token. Coding runs are acp_gate's. Reuses webhook_gate's
helpers. Usage: agents_gate.py [base_url] [stub_url]"""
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
SETTLED = ("done", "failed", "skipped", "cancelled")
RETIRED_TOOLS = ("read_pr", "search_tasks", "suggest_fields", "add_checklist", "comment_on_pr",
                 "write_note", "move_task")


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
    # neojac serves an app from one process, with nothing above it to start it
    # again: FLOWLINE_GATE_RESTART names the command that starts the server
    # this gate was given, and acp_gate kills the server mid run with it.
    if not os.environ.get("FLOWLINE_GATE_RESTART"):
        return []
    port = wg.BASE.rsplit(":", 1)[-1].strip("/")
    found = subprocess.run(["lsof", "-ti", f"tcp:{port}", "-sTCP:LISTEN"], capture_output=True, text=True).stdout.split()
    return [int(p) for p in found]


def no_ai_lines(task_id):
    return [a for a in task_log(task_id) if " AI " in a or "AI code review" in a]


def switch_suite():
    """The switch reads back, and with no agent nothing queues or is logged."""
    wg.login("agents")
    pid = project()
    line = seeded()
    bid, rid = line.get("Building", {}).get("id", ""), line.get("In review", {}).get("id", "")
    check("the two steps", bool(bid and rid), line)
    check("a fresh workspace has AI off", walker("GetAiSettings").get("enabled") is False)
    made = walker("CreateTask", {"title": "Add rate limits", "project_id": pid, "step_id": bid})
    t = update(made, pr_link=f"https://github.com/{REPO}/pull/7")
    tid = t.get("id", "")
    check("a task on Building with a linked PR", t.get("pr_link", "").endswith("/pull/7"), t)
    move(tid, rid)
    check("with AI off, a move queues nothing and logs no AI", runs(tid) == [] and no_ai_lines(tid) == [],
          task_log(tid))
    on = walker("SetAiEnabled", {"enabled": True})
    check("the switch turns on and reads back", on.get("enabled") is True
          and walker("GetAiSettings").get("enabled") is True, on)
    move(tid, bid)
    landed = move(tid, rid)
    check("with AI on and no agent, a move queues nothing and logs no AI",
          runs(tid) == [] and no_ai_lines(tid) == [] and landed.get("ai_state") == "", task_log(tid))
    check("  and no step carries an AI mark", all(st.get("ai") == [] for st in flow_steps().values()), flow_steps())
    check("  and the AI page lists no run", walker("ListAgentRuns").get("rows") == [])
    home = wg.TOKEN
    wg.login("agents-b")
    check("another workspace has its own switch, off", walker("GetAiSettings").get("enabled") is False)
    check("  and sees none of the task's runs", runs(tid) == [])
    wg.TOKEN = home


def agent_suite():
    """An agent runs on the workspace's own Anthropic key: no other provider
    takes one, the key is never reported, the retired review tools are
    refused, and an agent that does not code never queues. Needs
    FLOWLINE_SECRETS_KEY on the server."""
    wg.login("agents-byok")
    pid = project()
    line = seeded()
    role = seeded_role("Product Engineer")
    bid, rid = line.get("Building", {}).get("id", ""), line.get("In review", {}).get("id", "")
    walker("SetAiEnabled", {"enabled": True})
    keys = walker("ListAiKeys")
    check("agent: the server can seal a key", keys.get("secrets_ready") is True and keys.get("models") == [], keys)
    check("agent: Anthropic is the only provider", [p.get("key") for p in keys.get("providers", [])]
          == ["anthropic"], keys.get("providers"))
    for provider in ("openai", "custom"):
        got = walker("SaveProviderKey", {"provider": provider, "api_key": SECRET})
        check(f"agent: a key for {provider} is refused", got.get("error") == "unknown_provider", got)

    setup = {"name": "Helper", "role_id": role.get("id", ""), "steps": [rid], "tools": ["read_task"],
             "access": {"suggest": True, "write": True}, "mode": "suggest", "prompt": "Help.", "rules": "Be brief.",
             "model": "anthropic:claude-sonnet-5-5"}
    retired = {t: walker("SaveAgent", {**setup, "tools": ["read_task", t]}).get("error") for t in RETIRED_TOOLS}
    check("agent: every retired review tool is refused", set(retired.values()) == {"bad_tool"}, retired)
    other = walker("SaveAgent", {**setup, "model": "openai:gpt-4o-mini"})
    check("agent: another provider's model is refused", other.get("error") == "bad_model", other)
    made = walker("SaveAgent", setup).get("agent") or {}
    aid = made.get("id", "")
    check("agent: saved off, and an agent that does not code does not run", bool(aid)
          and made.get("enabled") is False and made.get("runs") is False, made)
    # The gated server names no sandbox host, so nothing that needs one can be saved.
    coder = {**setup, "name": "Coder", "steps": [bid], "duties": ["implement"], "runner": "claude",
             "tools": ["read_task", "read_repo", "edit_repo", "run_commands", "open_pr"]}
    check("agent: the keys say so, for the dialog", walker("ListAiKeys").get("sandbox_ready") is False)
    refused = walker("SaveAgent", coder)
    check("agent: the Implement duty is refused with no sandbox host", refused.get("error") == "no_sandbox", refused)
    alone = [walker("SaveAgent", {**coder, "duties": [], "tools": [t]}).get("error")
             for t in ("read_repo", "edit_repo", "run_commands", "open_pr")]
    check("agent: and so is each repository tool on its own", alone == ["no_sandbox"] * 4, alone)
    refused = walker("SaveAgent", {**coder, "agent_id": aid})
    check("agent: and a saved agent cannot be turned into one", refused.get("error") == "no_sandbox"
          and [a.get("tools") for a in (reports("ListAgents") or [[]])[0]] == [setup["tools"]], refused)
    refused = walker("SetAgentEnabled", {"agent_id": aid, "enabled": True})
    check("agent: cannot be switched on without a key", refused.get("error") == "no_model", refused)

    walker("SaveProviderKey", {"provider": "anthropic", "api_key": SECRET})
    seen = json.dumps([walker("ListAiKeys"), reports("ListAgents")])
    check("agent: the key is never reported, only its last four", SECRET not in seen and SECRET[-4:] in seen, seen[:200])
    on = walker("SetAgentEnabled", {"agent_id": aid, "enabled": True})
    check("agent: switched on once Anthropic has a key", (on.get("agent") or {}).get("enabled") is True, on)
    check("agent: an agent that does not code marks no step", flow_steps().get("In review", {}).get("ai") == [],
          flow_steps().get("In review"))
    t = walker("CreateTask", {"title": "Agent on", "project_id": pid, "step_id": bid})
    t = update(t, pr_link=f"https://github.com/{REPO}/pull/22")
    move(t["id"], rid)
    check("agent: and a landing on its step queues nothing", runs(t["id"]) == [] and no_ai_lines(t["id"]) == [],
          (runs(t["id"]), task_log(t["id"])))

    walker("RemoveProviderKey", {"provider": "anthropic"})
    listed = (reports("ListAgents") or [[]])[0]
    check("agent: removing the key switches the agent off", listed and listed[0].get("enabled") is False, listed)

    home = wg.TOKEN
    wg.login("agents-byok-b")
    check("agent: another workspace sees no agents or keys", (reports("ListAgents") or [[]])[0] == []
          and not any(p.get("connected") for p in walker("ListAiKeys").get("providers", [])))
    foreign = walker("SetAgentEnabled", {"agent_id": aid, "enabled": True})
    check("agent: another workspace cannot switch it on", foreign.get("error") == "not_found", foreign)
    wg.TOKEN = home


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
    switch_suite()
    agent_suite()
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
