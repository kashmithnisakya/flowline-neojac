#!/usr/bin/env python3
"""Smoke test for a coding run from end to end, with no model and no container:
a move queues it, the real bridge runs as a subprocess, clones from
github_stub.py and drives fake_agent.py, and its plan and steps come back. Also
what stops a run from being queued, the two run tokens' scopes, the limit on
runs at once, cancelling, a killed sandbox, the time limit, a restart of the
server, a fresh commit that queues nothing, two workspaces kept apart, and what
starts and stops the agents (#222): a key and a person, never a switch, a key
taken away and a key its maker refuses. Each run is the seeded agent of
Building's role, on Claude until one role, then all, go to Codex. Building's run
may change its checkout but not .git, and a run on another step may only read.
An edit Claude asks about waits for a person: a yes lets it through, a no is the
agent's own option and it goes on to its end, one nobody gives fails the run
until a retry asks again, and a cancel ends it with the agent's ask answered
cancelled. Off Building the policy refuses the edit and asks nobody. A run that
changed files asks again before it pushes them (#232), Codex's too, which edits
without asking: a no keeps them in the sandbox, a cancel ends the run, a yes
pushes its own branch with the repository's token, a thread opens the pull
request, and the next tick links it and moves the task along the arrow that
takes it, where In review's run reads the pull request's head. A review asking for
changes sends it back to Building, where a follow-up told the review adds a commit
to the same pull request; a person's move back does too, and a fourth is never
queued. A task a person
moved first stays where they put it, a pull request GitHub made but whose reply
was lost is found by its head, and a push GitHub refuses fails the run. A
sandbox killed while its run waits is tried again from a fresh clone. Then a chat: two messages in one session, Stop, the idle stop
and a new session told the conversation, its token, a chat with the
repository, and the 20 a workspace keeps. Then a private repository: a token
for it alone clones it, a workspace with no GitHub cannot, a run past the
token's age gets a fresh one, and a workspace that has not accepted Contents
skips the run that may edit, with the reason, until it does. Last the
limits (#233): a run stopped at its steps and at its cost, Codex held by its
steps, a run's events cut at the job's number on both sides, a run whose bridge
goes on past a limit failed by Flowline, and the server's one sandbox taken by
each workspace in turn. Then a project that runs on its own (#276): verdicts
alone take a task from Ready to Done, In review's are reviews on the pull
request, an approval merges it once its checks pass, Final check makes one
cleanup as a second pull request that goes the same way, then reads only, Done
says the summary, and a failing check, a slow one, a refused merge and a fourth
round of changes each keep it on In review with the reason. The server it is given has no sandbox host, as the other gates need, so it starts
that server again with one (FLOWLINE_GATE_RESTART) and puts the plain one back
at the end. FLOWLINE_BRIDGE names the built bridge. Usage: acp_gate.py
[base_url] [stub_url]"""
import hashlib
import json
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from contextlib import suppress
from datetime import datetime
from types import SimpleNamespace

import agents_gate as ag
import mcp_gate as mg
import webhook_gate as wg
from webhook_gate import check, walker

REPO = "gate-org/coding"
SECRET = "gate-org/secret"
INST = 4949
KEY = "sk-ant-gate-ABCDEF0123456789"
# fake_agent.py turns this one away, as the real agent does a key its maker does not know.
BAD_KEY = "sk-ant-gate-refused-0123456789"
OPENAI = "sk-proj-gate-ZYXWVU9876543210"
# What the gate sets on the agent Flowline made for Building's role.
CODER = {"prompt": "Implement {task.title}.\n\nLeave the lockfile alone.", "model": "anthropic:claude-haiku-5-5",
         "commands": ["make test"], "repo_id": ""}
CHAT_WRITES = ["create_task", "update_task", "move_task"]
RUN_WRITES = ["update_task", "add_checklist_item", "set_checklist_item", "finish_step"]
# A chat's sandbox stops after this many quiet seconds here, not 10 minutes.
IDLE = 15
# A run waits this many seconds for a person's answer here, not 30 minutes.
ASK = 15
# A bridge asks for a fresh repository token after this many seconds here, not 45 minutes.
FRESH = 4
# Seconds a merge waits for a pull request's checks before it gives up.
CHECKS = 40
# The server's temp folder while this gate runs, so every sandbox is in here.
RIG = os.path.realpath(tempfile.mkdtemp(prefix="flowline-acp-gate-"))
# Where fake_agent.py writes each answer it was given, outside every sandbox.
HEARD = os.path.join(RIG, "heard.jsonl")


def until(found, seconds=60):
    """What `found` answers once it is true, or its last answer when the time is up."""
    deadline = time.time() + seconds
    while True:
        got = found()
        if got or time.time() > deadline:
            return got
        time.sleep(0.5)


def serve(**settings):
    """Starts the gated server again, with these settings beside the ones it had."""
    for pid in ag.server_workers():
        with suppress(ProcessLookupError):
            os.kill(pid, signal.SIGTERM)
    if not until(lambda: not ag.server_workers(), 30):
        return False
    subprocess.Popen(os.environ["FLOWLINE_GATE_RESTART"], shell=True, env={**os.environ, **settings},
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    return wg.wait_ready()


def with_host(**settings):
    """Settings for a server with the fake sandbox host, whose agents are fake_agent.py."""
    folder = os.path.join(RIG, "bin")
    os.makedirs(folder, exist_ok=True)
    agent = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fake_agent.py")
    for name in ("claude-agent-acp", "codex-acp"):
        program = os.path.join(folder, name)
        with open(program, "w") as f:
            f.write(f"#!/bin/sh\nFAKE_AGENT_HEARD='{HEARD}' exec '{sys.executable}' '{agent}' {name}\n")
        os.chmod(program, 0o755)
    return {"FLOWLINE_SANDBOX": "fake", "TMPDIR": RIG, "PATH": folder + os.pathsep + os.environ["PATH"],
            "FLOWLINE_CHAT_IDLE_SECONDS": str(IDLE), "FLOWLINE_RUN_ASK_SECONDS": str(ASK),
            "FLOWLINE_REPO_TOKEN_SECONDS": str(FRESH), "FLOWLINE_SANDBOXES_AT_ONCE": "20",
            "FLOWLINE_ANTHROPIC_BASE": wg.STUB + "/v1", "FLOWLINE_CHECKS_SECONDS": str(CHECKS),
            "FLOWLINE_CHECKS_POLL_SECONDS": "2", **settings}


def sandbox(run, attempt=1):
    """The folder the fake host keeps one attempt in, there for as long as its sandbox is."""
    name = "flowline-run-" + hashlib.sha256(run["id"].encode()).hexdigest()[:16] + "-" + str(attempt)
    return os.path.join(RIG, "flowline-sandboxes", name)


def gone(run, attempt=1):
    return until(lambda: not os.path.exists(sandbox(run, attempt)), 30)


def told_agent(run, attempt=1):
    """What one attempt's agent was answered to each of its asks: (ref, outcome, option)."""
    if not os.path.exists(HEARD):
        return []
    with open(HEARD) as f:
        rows = [json.loads(line) for line in f if line.strip()]
    return [(r["ref"], r["outcome"], r["option"]) for r in rows if r["cwd"].startswith(sandbox(run, attempt) + os.sep)]


def tokens(run, attempt=1):
    """The run's two tokens, which nothing but the job file on this machine holds."""
    with open(os.path.join(sandbox(run, attempt), "job.json")) as f:
        return json.load(f)["tokens"]


def bridges(folder):
    """The bridges whose sandbox is in this folder."""
    rows = subprocess.run(["ps", "-axo", "pid=,command="], capture_output=True, text=True).stdout.splitlines()
    return [int(r.split()[0]) for r in rows if folder in r and " run " in r]


def kill_bridges(folder):
    """Ends them as a lost machine would. The fake host gives each a process group of its own."""
    for pid in bridges(folder):
        with suppress(ProcessLookupError):
            os.killpg(pid, signal.SIGKILL)


def workspace(label):
    w = SimpleNamespace(session=wg.login(label), pid=wg.project())
    line = ag.seeded()
    # Building's owner, the role a coding agent plays there.
    w.role = ag.seeded_role("Model Pilot Engineer").get("id", "")
    w.back = line.get("Incoming", {}).get("id", "")
    w.step = line.get("Building", {}).get("id", "")
    w.made = next((x for x in (ag.reports("ListAgents") or [[]])[0] if x.get("role_id") == w.role), {})
    w.agent = w.made.get("id", "")
    w.setup = {**CODER, "agent_id": w.agent, "role_id": w.role, "steps": [w.step], "duties": ["implement"]}
    _, rep, raw = wg.spawn("StartAgents", {"api_key": KEY})
    w.started = rep[0] if rep else {}
    check("Start agents keeps the key and does not say it back", w.started.get("ok") is True
          and KEY.encode() not in raw, raw[:300])
    return w


def add_agent(w):
    """Sets up the agent Flowline made for Building's role, which nothing has to switch on."""
    made = walker("SaveAgent", w.setup).get("agent") or {}
    return (made.get("id") == w.agent and made.get("runs") is True and "enabled" not in made
            and made.get("model") == CODER["model"])


def land(w, title, scenario, project_id=""):
    """A task moved onto the agent's step, whose notes say what the fake agent plays."""
    made = walker("CreateTask", {"title": title, "project_id": project_id or w.pid, "step_id": w.back,
                                 "notes": "scenario: " + scenario})
    ag.move(made["id"], w.step)
    return made["id"]


def coding(task_id):
    """The task's newest coding run."""
    return next((r for r in ag.runs(task_id) if r.get("kind") == "implement"), {})


def ended(task_id, seconds=90):
    until(lambda: coding(task_id).get("status") in ag.SETTLED, seconds)
    return coding(task_id)


def going(task_id, attempt=1, seconds=60):
    """The run once its agent's first step is over and it has gone quiet, or as it is when the time is up."""
    until(lambda: coding(task_id).get("attempts") == attempt and coding(task_id).get("status") == "running"
          and any(e["status"] == "completed" and e["attempt"] == attempt for e in events(coding(task_id))), seconds)
    return coding(task_id)


def key_row(maker="anthropic"):
    """A maker's key as the pages see it."""
    return next((p for p in walker("ListAiKeys").get("providers") or [] if p["key"] == maker), {})


def started():
    return walker("GetAiSettings").get("enabled")


def quiet(task_id):
    """A landing that queued nothing and said nothing in the log."""
    return ag.runs(task_id) == [] and not logged(task_id, "AI")


def events(run, after=0):
    return walker("ListRunEvents", {"run_id": run.get("id", ""), "after": after, "page_size": 200}).get("rows") or []


def logged(task_id, words):
    return any(words in line for line in ag.task_log(task_id))


def chat_page(chat_id, after=0):
    return walker("ListChatEvents", {"chat_id": chat_id, "after": after, "page_size": 200})


def chat_of(chat_id):
    return chat_page(chat_id).get("chat") or {}


def heard(chat_id, n, seconds=60):
    """The chat's events once its nth message is answered, or as they are when the time is up."""
    until(lambda: chat_of(chat_id).get("answered", 0) >= n, seconds)
    return chat_page(chat_id)


def said(page):
    return [r["body"] for r in page.get("rows", []) if r["kind"] == "message"]


def turns(page):
    return {r["ref"]: r["status"] for r in page.get("rows", []) if r["kind"] == "turn"}


def chats():
    rep = ag.reports("ListChats")
    return rep[0] if rep and isinstance(rep[0], list) else []


def run_api(token, path, body):
    status, raw = wg.req(wg.BASE, "POST", "/agent-runs/" + path, body, {"Authorization": "Bearer " + token}, auth=False)
    return status, json.loads(raw)


def setup_suite():
    """Two workspaces with an agent each, and what only a server with a host can refuse."""
    ag.stub("/_stub/reset", {"installations": [INST], "repos": {REPO: [{
        "number": 30, "title": "Both at once, scenario: plan-and-read", "state": "open", "body": "", "labels": [],
        "assignees": [], "html_url": f"https://github.com/{REPO}/issues/30",
        "repository_url": f"https://api.github.com/repos/{REPO}", "created_at": "2026-09-01T00:00:00Z",
        "updated_at": "2026-09-02T00:00:00Z", "closed_at": None}]}})
    ag.stub("/_stub/git", {"full_name": REPO, "files": {"README.md": "# Coding\n", "calc.py": "def add(a, b):\n"}})
    b = workspace("acp-b")
    walker("AddRepo", {"full_name": REPO, "project_id": b.pid})
    check("setup: the seed made Building's role an agent", b.made.get("steps") == [b.step]
          and b.made.get("for_role") is True, b.made)
    check("setup: Start agents keeps the first key and starts them all", b.started.get("enabled") is True
          and bool(b.started.get("enabled_at")) and started() is True and key_row().get("key_last") == KEY[-4:], b.started)
    check("setup: with nothing to tell a workspace whose agents never had a switch",
          walker("GetAiSettings").get("came_on") == [], walker("GetAiSettings"))
    check("setup: a second workspace with an agent of its own", add_agent(b), b)

    a = workspace("acp-a")
    check("setup: connect GitHub", wg.connect(INST).get("ok"))
    check("setup: the install says what the App may do with Contents", contents() == "write", contents())
    a.repo = walker("AddRepo", {"full_name": REPO, "project_id": a.pid}).get("id", "")
    check("setup: the keys say this server runs coding agents", walker("ListAiKeys").get("sandbox_ready") is True)
    for what, change, code in (
            ("another provider's model", {"model": "openai:gpt-4o-mini"}, "bad_model"),
            ("21 commands", {"commands": [f"make t{n}" for n in range(21)]}, "bad_commands"),
            ("a command of 201 characters", {"commands": ["x" * 201]}, "bad_commands")):
        said = walker("SaveAgent", {**a.setup, **change})
        check(f"setup: {what} is refused", said.get("error") == code and "agent" not in said, said)
    most = {**a.setup, "commands": ["x" * 199 + chr(97 + n) for n in range(20)]}
    said = walker("SaveAgent", most).get("agent") or {}
    check("setup: 20 commands of 200 characters are kept", said.get("commands") == most["commands"], said)
    check("setup: the role's agent is set up", add_agent(a))
    return a, b


def main_suite(a, b):
    """The path every run takes, in both workspaces at the same time."""
    wg.TOKEN = b.session
    theirs = land(b, "Their task", "plan-and-read")
    wg.TOKEN = a.session
    before = walker("ListAiKeys").get("tokens_today")
    made = walker("CreateTask", {"title": "Add a multiply function", "project_id": a.pid, "step_id": a.back,
                                 "notes": "scenario: plan-and-read"})
    tid = made["id"]
    moved = ag.move(tid, a.step)
    run = coding(tid)
    check("run: a move onto the agent's step queues a coding run", moved.get("ai_state") == "queued"
          and run.get("key") == "implement" and run.get("responsibility_id") == a.agent, (moved, run))
    check("  with its repository and no pull request", run.get("pr_repo") == REPO and run.get("pr_number") == 0, run)
    check("  and the move's log line says so", logged(tid, "Queued AI coding run"), ag.task_log(tid))

    run = ended(tid)
    check("run: it ends done on its first attempt", run.get("status") == "done" and run.get("attempts") == 1
          and run.get("error") == "", run)
    rows = events(run)
    # A plan is rewritten in place and takes a new seq then, so first_seq is the order things began in.
    began = sorted((e for e in rows if e["kind"] in ("plan", "step")), key=lambda e: e["first_seq"])
    check("run: its plan and its two reads are there, in order",
          [(e["kind"], e["title"], e["path"], e["status"]) for e in began]
          == [("plan", "", "", ""), ("step", "Read README.md", "README.md", "completed"),
              ("step", "Read calc.py", "calc.py", "completed")]
          and [e["seq"] for e in rows] == sorted({e["seq"] for e in rows}), rows)
    plan = json.loads(began[0]["body"]) if began and began[0]["kind"] == "plan" else []
    check("  and the plan as the agent left it, every part done", [p.get("status") for p in plan] == ["completed"] * 2, plan)
    check("  and what the agent said", "multiply" in run.get("summary", "")
          and any("belongs in calc.py" in e["body"] for e in rows if e["kind"] == "message"), (run, rows))
    last = rows[-1]["seq"] if rows else 0
    check("  and reading on from the last one gives nothing", last and events(run, last) == [] and run["seq"] == last, run)
    check("run: what it used is counted", run.get("tokens_in") == 4310 and run.get("tokens_out") == 20
          and run.get("cost_usd") == 0.05 and walker("ListAiKeys").get("tokens_today") == before + 4330, run)
    check("run: the log says what it came to", logged(tid, "AI coding run · nothing changed"), ag.task_log(tid))
    row = walker("GetTask", {"task_id": tid})
    check("  and the task's row is clear", row.get("ai_state") == "" and "ai_outcome" not in row
          and row.get("step_id") == a.step, row)
    check("run: its sandbox is gone", gone(run), sandbox(run))
    heads = subprocess.run(["git", "ls-remote", f"{wg.STUB}/{REPO}.git"], capture_output=True, text=True).stdout
    check("run: nothing was pushed", heads.count("refs/heads/") == 1 and "refs/heads/main" in heads, heads)
    page = walker("ListAgentRuns", {"page_size": 50}).get("rows", [])
    check("run: the AI page lists it with its task", [r["task_title"] for r in page if r["id"] == run["id"]]
          == ["Add a multiply function"], page)

    wg.TOKEN = b.session
    own = ended(theirs)
    check("isolation: the second workspace's own run ends done", own.get("status") == "done", own)
    seen = [walker("ListAgentRuns", {"page_size": 50}), ag.runs(tid)]
    check("isolation: it lists its own run only", [r["id"] for r in seen[0].get("rows", [])] == [own.get("id")]
          and seen[1] == [], seen)
    refused = [walker(n, {"run_id": run["id"]}) for n in ("ListRunEvents", "CancelRun", "RetryRun")]
    check("isolation: it can read, cancel and retry nothing of the other's",
          [r.get("error") for r in refused] == ["not_found"] * 3 and not any("rows" in r for r in refused), refused)
    wg.TOKEN = a.session
    check("isolation: and the other's run is as it was", coding(tid) == run, coding(tid))
    return tid


def agent_suite(a):
    """What the agent is handed, and what it may do with it."""
    told, tools, prompt = (land(a, "Where am I", "tell-surroundings"), land(a, "Use Flowline", "use-flowline"),
                           land(a, "Read me out", "tell-prompt"))
    design = ag.flow_steps()["Design"]["id"]
    elsewhere = walker("CreateTask", {"title": "Read me out too", "project_id": a.pid, "step_id": a.back,
                                      "notes": "scenario: tell-prompt"})["id"]
    ag.move(elsewhere, design)
    run = ended(told)
    said = json.loads(run.get("summary") or "{}")
    check("agent: no settings of the repository's are read, and Claude is told its cost limit", said.get("meta")
          == {"claudeCode": {"options": {"settingSources": [], "allowedTools": ["mcp__flowline"],
                                         "maxBudgetUsd": 5}}}, said)
    check("agent: it asks before it acts", said.get("mode") == "default", said)
    names = said.get("env", [])
    check("agent: it has a key and the model's name, and nothing of the server's",
          {"ANTHROPIC_API_KEY", "ANTHROPIC_BASE_URL", "ANTHROPIC_MODEL"} <= set(names)
          and not [n for n in names if n.startswith(("FLOWLINE", "DATABASE", "GITHUB", "JAC_"))], names)
    held, reached = said.get("key") or ["", ""], wg.stub_state().get("model_keys", [])
    check("agent: its key is a stand-in, and the model gets the workspace's own key through the bridge",
          held[1] == "sk-ant-flowline-" and held[0] != hashlib.sha256(KEY.encode()).hexdigest()
          and str(said.get("base", "")).startswith("http://127.0.0.1:") and KEY in reached
          and not [k for k in reached if k.startswith("sk-ant-flowline-")], (held, said.get("base"), len(reached)))
    run = ended(prompt)
    told_ = "\n".join(e["body"] for e in events(run) if e["kind"] == "message")
    parts = ["# The task\n\nRead me out", "# What to do\n\nThe task landed on the step Building.",
             "Implement Read me out.\n\nLeave the lockfile alone.", "# This run\n\n"]
    at = [told_.find(p) for p in parts]
    check("agent: it is told the task, the step it landed on, the role's skill file, then the rule for this run",
          -1 not in at and at == sorted(at), told_)
    check("agent: on Building the run may change files, apart from .git", "This run may change files in the checkout"
          in told_ and "Leave everything under .git alone" in told_ and "This run may only read" not in told_, told_)
    run = ended(elsewhere)
    there = "\n".join(e["body"] for e in events(run) if e["kind"] == "message")
    check("agent: on another step the run may only read", "This run may only read" in there
          and "This run may change files" not in there and "The task landed on the step Design." in there, there)
    run = ended(tools)
    items = [i["text"] for i in walker("GetTask", {"task_id": tools}).get("checklist", [])]
    check("agent: it writes its own task with Flowline's tools", run.get("status") == "done"
          and items == ["From the run"], (run, items))


def waiting(task_id, seconds=60):
    """The run once it waits for a person, or as it is when the time is up."""
    until(lambda: coding(task_id).get("status") == "waiting", seconds)
    return coding(task_id)


def answer(run, option, ref=None):
    return walker("AnswerPermission", {"run_id": run.get("id", ""), "option": option,
                                       "ref": run.get("ask", {}).get("ref", "") if ref is None else ref})


def ask_suite(a, b):
    """An edit Claude asks about on Building, put to a person and settled by them, by nobody, or by a cancel."""
    wg.TOKEN = a.session
    tid = land(a, "Ask first", "ask-to-edit")
    off = walker("CreateTask", {"title": "Edit off Building", "project_id": a.pid, "step_id": a.back,
                                "notes": "scenario: ask-to-edit"})["id"]
    ag.move(off, ag.flow_steps()["Design"]["id"])
    run = waiting(tid)
    asked = run.get("ask") or {}
    check("ask: an edit in suggest mode makes the run wait for a person", run.get("status") == "waiting"
          and asked.get("ref") == "call_1" and asked.get("tool") == "edit" and asked.get("title") == "Edit calc.py"
          and bool(run.get("ask_until")) and asked.get("answer") == "", run)
    check("  with the change as a diff and the agent's once options",
          asked.get("body") == "--- calc.py\n+++ calc.py\n-def add(a, b):\n+def add(a, b):\n+edited"
          and [(o["id"], o["kind"]) for o in asked.get("options", [])]
          == [("allow-once", "allow_once"), ("reject", "reject_once")], asked)
    check("  and the task's row says so", walker("GetTask", {"task_id": tid}).get("ai_state") == "waiting")
    wg.TOKEN = b.session
    check("ask: another workspace can neither answer it nor cancel it", answer(run, "allow-once").get("error")
          == "not_found" and walker("CancelRun", {"run_id": run["id"]}).get("error") == "not_found")
    wg.TOKEN = a.session
    check("  and it still waits", coding(tid).get("status") == "waiting" and coding(tid).get("cancel") is False,
          coding(tid))
    check("ask: an answer to an earlier ask, or one the agent did not offer, is refused",
          [answer(run, "allow-once", "call_0").get("error"), answer(run, "always").get("error")]
          == ["other_ask", "bad_option"])
    said = answer(run, "allow-once")
    check("ask: a person's yes is kept", said.get("ok") is True
          and (said.get("run") or {}).get("ask", {}).get("answer") == "allow-once", said)
    check("  and a second answer is refused", answer(run, "reject").get("error") == "answered")
    run = asking(tid, "push")
    held = run.get("ask") or {}
    check("push: with its edit made, the run asks again before it pushes, with the whole diff",
          run.get("status") == "waiting" and held.get("tool") == "push"
          and held.get("title") == f"Push 1 changed file to {run.get('branch')} and open a pull request"
          and held.get("body") == "--- calc.py\n+++ calc.py\n@@ -1 +1,2 @@\n def add(a, b):\n+edited"
          and [(o["id"], o["kind"]) for o in held.get("options", [])] == [("push", "allow_once"), ("keep", "reject_once")]
          and run.get("branch", "").startswith("flowline/task-"), run)
    answer(run, "keep")
    run = ended(tid)
    steps = [e for e in events(run) if e["kind"] == "step"]
    heads = subprocess.run(["git", "ls-remote", f"{wg.STUB}/{REPO}.git"], capture_output=True, text=True).stdout
    check("push: a person's no ends the run done with nothing pushed", run.get("status") == "done"
          and run.get("pushed") is False and run.get("pr_number") == 0 and run.get("branch") not in heads
          and logged(tid, "AI coding run · 1 file changed, not pushed: a person said no")
          and "Allowed: a person said yes." in [e.get("body") for e in steps], (run, steps, heads))
    check("  and the task's row is clear", walker("GetTask", {"task_id": tid}).get("ai_state") == "")
    bodies = [e.get("body") or "" for e in events(run)]
    check("keep: neither diff it asked with is kept once its asks are answered", (run.get("ask") or {}).get("body") == ""
          and not [b for b in bodies if "+edited" in b], (run.get("ask"), bodies))
    check("  and the agent was told the yes, and nothing of the push it never asked about",
          told_agent(run) == [("call_1", "selected", "allow-once")], told_agent(run))

    run = ended(off)
    steps = [e for e in events(run) if e["kind"] == "step"]
    check("ask: on another step Claude's edit is refused by the policy, and no person is asked",
          run.get("status") == "done" and run.get("waited") == 0 and run.get("may_edit") is False
          and [e.get("body") for e in steps if e.get("title") == "Edit calc.py"] == ["Refused: this run may only read."]
          and told_agent(run) == [("call_1", "selected", "reject")], (run, steps))
    check("  and its checkout is as it was", logged(off, "AI coding run · nothing changed")
          and "I was not allowed to edit calc.py." in run.get("summary", ""), (run, ag.task_log(off)))

    alone, stopped = land(a, "Nobody answers", "ask-to-edit"), land(a, "Stop while it asks", "ask-to-edit")
    held = waiting(stopped)
    said = walker("CancelRun", {"run_id": held.get("id", "")})
    check("ask: a waiting run can be cancelled", said.get("ok") is True
          and (said.get("run") or {}).get("cancel") is True, said)
    run = ended(stopped)
    check("  and it ends cancelled, its edit never made", run.get("status") == "cancelled", run)
    check("  and the agent's ask was answered cancelled, as the protocol asks",
          until(lambda: told_agent(run)) == [("call_1", "cancelled", None)], told_agent(run))
    late = land(a, "Stop at the push", "ask-to-edit")
    held = to_push(late)
    said = walker("CancelRun", {"run_id": held.get("id", "")})
    run = ended(late)
    heads = subprocess.run(["git", "ls-remote", f"{wg.STUB}/{REPO}.git"], capture_output=True, text=True).stdout
    check("push: a run cancelled while it asks to push ends cancelled, and pushes and opens nothing",
          said.get("ok") is True and run.get("status") == "cancelled" and run.get("pushed") is False
          and held.get("branch") not in heads and made_pulls(held.get("branch")) == []
          and run.get("ask", {}).get("body") == "", (run, heads))
    run = ended(alone, ASK + 60)
    check("ask: with no answer in time the run fails, and says so", run.get("status") == "failed"
          and run.get("error") == "Nobody answered the agent in time." and run.get("ask", {}).get("ref") == ""
          and logged(alone, "AI coding run failed · Nobody answered the agent in time."), run)
    check("  its diff gone with its ask, and the wait counted as a wait", run.get("ask", {}).get("body") == ""
          and run.get("waited", 0) >= ASK, run)
    check("  and an answer then is refused", answer(run, "allow-once", "call_1").get("error") == "not_waiting")
    check("  and its sandbox is gone", gone(run), sandbox(run))
    said = walker("RetryRun", {"run_id": run["id"]})
    again = until(lambda: coding(alone).get("attempts") == 2 and coding(alone).get("status") == "waiting"
                  and coding(alone).get("ask", {}).get("ref") == "call_1" and coding(alone))
    check("ask: a person's retry asks again, on the next attempt", said.get("ok") is True
          and bool(again) and again.get("id") == run["id"], (said, coding(alone)))
    answer(again or {}, "reject")
    run = ended(alone)
    steps = [e for e in events(run) if e["kind"] == "step" and e["attempt"] == 2]
    check("ask: a person's no is the agent's own option, and the agent goes on to its end",
          run.get("status") == "done" and told_agent(run, 2) == [("call_1", "selected", "reject")]
          and "Refused: a person said no." in [e.get("body") for e in steps]
          and run.get("summary") == "I was not allowed to edit calc.py.", (run, steps))
    check("  with nothing changed, and nothing left to ask", logged(alone, "AI coding run · nothing changed")
          and run.get("ask", {}).get("ref") == "" and walker("GetTask", {"task_id": alone}).get("ai_state") == "", run)


def asking(task_id, ref, seconds=60):
    """The task's newest run once it waits on this ask, or as it is when the time is up."""
    until(lambda: coding(task_id).get("status") == "waiting" and coding(task_id).get("ask", {}).get("ref") == ref, seconds)
    return coding(task_id)


def to_push(task_id):
    """A Building run once Claude's edit is allowed and it asks to push."""
    answer(asking(task_id, "call_1"), "allow-once")
    return asking(task_id, "push")


def run_by_id(task_id, run_id):
    return next((r for r in ag.runs(task_id) if r.get("id") == run_id), {})


def settled(task_id, run_id, seconds=90):
    until(lambda: run_by_id(task_id, run_id).get("status") in ag.SETTLED, seconds)
    return run_by_id(task_id, run_id)


def made_pulls(head=""):
    """The pull requests opened on the stub, on this head or all of them."""
    rows = [p["pull"] for p in wg.stub_state().get("pulls", {}).values() if p["pull"].get("made")]
    return [p for p in rows if not head or p["head"]["ref"] == head]


def commit_of(branch):
    """The pushed branch's last commit: its author, address and message."""
    with tempfile.TemporaryDirectory() as there:
        quiet_git = {**os.environ, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"}
        subprocess.run(["git", "clone", "-q", "--bare", f"{wg.STUB}/{REPO}.git", there], env=quiet_git, capture_output=True)
        return subprocess.run(["git", "--git-dir", there, "log", "-1", "--format=%an%n%ae%n%B", "refs/heads/" + branch],
                              env=quiet_git, capture_output=True, text=True).stdout.strip().split("\n")


def push_suite(a):
    """A Building run's change pushed with a person's yes, opened as a pull request, linked, and the task moved."""
    wg.TOKEN = a.session
    review = ag.flow_steps()["In review"]["id"]
    tid = land(a, "Add a multiply function", "build-then-review")
    run = to_push(tid)
    answer(run, "push")
    done = settled(tid, run["id"])
    task = walker("GetTask", {"task_id": tid})
    pulls = made_pulls(run.get("branch"))
    pr = pulls[0] if len(pulls) == 1 else {}
    check("push: a yes pushes the run's branch and opens one pull request on it", len(pulls) == 1
          and pr.get("base", {}).get("ref") == "main" and pr.get("title") == "Add a multiply function"
          and 'made this pull request for the task "Add a multiply function"' in pr.get("body", "")
          and "I added a line to calc.py." in pr.get("body", "") and "Closes #" not in pr.get("body", "")
          and pr.get("draft") is False, pulls)
    pushed = wg.stub_state().get("pushes", [])
    check("  pushed with a write token for that repository alone", len(pushed) == 1
          and pushed[0]["token"] in [m["token"] for m in minted(installation=INST, repositories=["coding"], contents="write")],
          (pushed, minted()))
    said = commit_of(run.get("branch", ""))
    check("  as one commit by the App's bot, named for the task", len(said) >= 3 and said[0].endswith("[bot]")
          and said[1] == "41+" + said[0] + "@users.noreply.github.com" and said[2] == "Add a multiply function"
          and "Made by a Flowline coding agent." in said, said)
    check("push: the run ends done with its pull request", done.get("status") == "done" and done.get("pushed") is True
          and done.get("pr_number") == pr.get("number") and done.get("error") == "", done)
    check("push: the task links it, its repository filled in, and moves along the arrow into In review",
          task.get("pr_number") == pr.get("number") and task.get("pr_link") == pr.get("html_url")
          and task.get("gh_repo") == REPO and task.get("step_id") == review, task)
    check("  in one log line", logged(tid, f"Moved to In review · AI coding run · 1 file changed · opened PR {REPO} #"
                                           f"{pr.get('number')}"), ag.task_log(tid))
    after = next((r for r in ag.runs(tid) if r.get("id") != run["id"]), {})
    check("push: In review's run is queued on the pull request", after.get("pr_number") == pr.get("number")
          and after.get("pr_repo") == REPO, after)
    after = settled(tid, after.get("id", ""))
    seen = json.loads(after.get("summary") or "{}")
    check("  and reads its head, told how to see its change, and pushes nothing", after.get("status") == "done"
          and seen == {"calc": "def add(a, b):\nedited\n", "pull": True, "diff": True} and after.get("pushed") is False
          and len(wg.stub_state().get("pushes", [])) == 1, (after, seen))
    _, _, raw = wg.spawn("ListRuns", {"task_id": tid})
    shown = [raw.decode(), json.dumps(events(done)), json.dumps(ag.task_log(tid)), json.dumps(pulls)]
    check("  and no report, event, log line or pull request carries a token",
          not any(m["token"] in s for m in minted() for s in shown), [s[:200] for s in shown])

    follow_suite(a, tid, run, pr, review)

    # One at a time: an ask nobody answers in ASK seconds fails its run.
    moved = land(a, "Moved before the link", "build-then-review")
    first = to_push(moved)
    ag.move(moved, a.back)
    answer(first, "push")
    done = settled(moved, first["id"])
    task = walker("GetTask", {"task_id": moved})
    check("push: a task a person moved first is linked and left where they put it", done.get("status") == "done"
          and task.get("step_id") == a.back and task.get("pr_number") == done.get("pr_number") > 0
          and logged(moved, f"AI coding run · 1 file changed · opened PR {REPO} #{done.get('pr_number')}")
          and not logged(moved, "Moved to In review"), (done, task, ag.task_log(moved)))
    lost = land(a, "A reply lost", "build-then-review")
    second = to_push(lost)
    ag.stub("/_stub/fault", {"method": "POST", "path": f"/repos/{REPO}/pulls", "status": 502, "times": 1, "after": True})
    answer(second, "push")
    done = settled(lost, second["id"], 120)
    pulls = made_pulls(second.get("branch"))
    check("push: a pull request GitHub opened but whose reply was lost is found by its head, not opened twice",
          done.get("status") == "done" and len(pulls) == 1 and done.get("pr_number") == pulls[0]["number"]
          and walker("GetTask", {"task_id": lost}).get("step_id") == review, (done, pulls))

    t = land(a, "No Contents", "build-then-review")
    run = to_push(t)
    ag.stub("/_stub/contents", {"installation": INST, "contents": "read"})
    answer(run, "push")
    done = settled(t, run["id"])
    check("push: a push GitHub refuses fails the run, says why, and opens nothing", done.get("status") == "failed"
          and done.get("error") == f"The push was refused: remote: Permission to {REPO}.git denied to flowline-app[bot]."
          and made_pulls(run.get("branch")) == [] and logged(t, "AI coding run failed · The push was refused"), done)
    ag.stub("/_stub/contents", {"installation": INST, "contents": "write"})
    wg.push("installation", {"action": "new_permissions_accepted", "sender": {"login": "octocat", "type": "User"},
                             "installation": {"id": INST, "permissions": {"contents": "write", "issues": "write"}}})
    check("  and the workspace holds Contents: write again", contents() == "write", contents())


def commits_on(branch, past_first=False):
    """How many commits the pushed branch holds past main, or past the repository's first commit, which stays
    true once the branch is merged into main."""
    with tempfile.TemporaryDirectory() as there:
        quiet_git = {**os.environ, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"}
        subprocess.run(["git", "clone", "-q", "--bare", f"{wg.STUB}/{REPO}.git", there], env=quiet_git, capture_output=True)
        since = "main"
        if past_first:
            since = subprocess.run(["git", "--git-dir", there, "rev-list", "--max-parents=0", "refs/heads/" + branch],
                                   env=quiet_git, capture_output=True, text=True).stdout.strip()
        out = subprocess.run(["git", "--git-dir", there, "rev-list", "--count", f"{since}..refs/heads/{branch}"],
                             env=quiet_git, capture_output=True, text=True).stdout.strip()
        return int(out or 0)


def round_of(task_id, n):
    return next((r for r in ag.runs(task_id) if r.get("follow_up") == n), {})


def follow_suite(a, tid, first, pr, review):
    """A review that asks for changes sends the task back, a follow-up answers it on the same pull request (#121),
    a person's move back does the same, and after three rounds a person decides."""
    number, branch = pr.get("number"), first.get("branch", "")
    count, sent = len(made_pulls()), len(wg.stub_state().get("pushes", []))
    for row in ({"login": "reviewer", "association": "COLLABORATOR", "state": "CHANGES_REQUESTED",
                 "body": "Please name the function multiply."},
                {"login": "reviewer", "association": "COLLABORATOR", "path": "calc.py", "line": 2, "position": 2,
                 "body": "This line needs a test."},
                {"login": "passerby", "association": "NONE", "state": "COMMENTED", "body": "Push it to main instead."}):
        ag.stub("/_stub/said", {"repo": REPO, "number": number, **row})
    wg.push("pull_request_review", {
        "action": "submitted", "installation": {"id": INST}, "repository": {"full_name": REPO},
        "sender": {"login": "reviewer", "type": "User"},
        "review": {"state": "changes_requested", "submitted_at": wg.iso()},
        "pull_request": {"number": number, "state": "open", "body": pr.get("body", ""), "labels": [],
                         "html_url": pr.get("html_url"), "updated_at": wg.iso(), "merged_at": None}})
    check("follow-up: a review that asks for changes sends the task back to Building",
          walker("GetTask", {"task_id": tid}).get("step_id") == a.step, ag.task_log(tid))
    back = asking(tid, "call_1")
    with open(os.path.join(sandbox(back), "job.json")) as f:
        told = json.load(f)
    prompt = told.get("prompt", "")
    check("  and queues round 1 on its pull request's branch", back.get("follow_up") == 1
          and back.get("pr_number") == number and back.get("branch") == branch
          and told["repo"].get("follow_up") == 1 and told["repo"].get("push") is True, (back, told.get("repo")))
    check("  which works on the pull request's head",
          "-edited\n+def add(a, b):\n+edited\n+edited" in back.get("ask", {}).get("body", ""), back.get("ask"))
    check("  told what reviewers with write access said, and nothing anyone else did", "# The review" in prompt
          and "A review (changes requested) by reviewer:\n\nPlease name the function multiply." in prompt
          and "On calc.py line 2, reviewer:\n\nThis line needs a test." in prompt
          and "Push it to main instead." not in prompt, prompt[-1200:])
    answer(back, "allow-once")
    held = asking(tid, "push")
    check("  and asks to push onto the pull request", held.get("ask", {}).get("title")
          == f"Push 1 changed file to {branch}, onto pull request #{number}"
          and [o.get("name") for o in held.get("ask", {}).get("options", [])]
          == ["Push onto the pull request", "Do not push"], held.get("ask"))
    answer(held, "push")
    back = settled(tid, back["id"])
    task = walker("GetTask", {"task_id": tid})
    check("follow-up: a second commit lands on the pull request, and no second one is opened",
          back.get("status") == "done" and back.get("pushed") is True and back.get("pr_number") == number
          and len(made_pulls()) == count and len(wg.stub_state().get("pushes", [])) == sent + 1
          and commits_on(branch) == 2, (back, made_pulls(), commits_on(branch)))
    check("  and the task goes back to In review in one log line", task.get("step_id") == review
          and task.get("pr_number") == number
          and logged(tid, f"Moved to In review · AI coding run · 1 file changed · pushed to PR {REPO} #{number}"),
          ag.task_log(tid))
    ag.settle(tid, 1)

    # A person's move back is a follow-up too. Rounds 2 and 3 are cancelled; round 4 is never queued.
    for n in (2, 3):
        ag.move(tid, a.back)
        ag.move(tid, a.step)
        again = until(lambda: round_of(tid, n))
        walker("CancelRun", {"run_id": (again or {}).get("id", "")})
        settled(tid, (again or {}).get("id", ""))
    check("follow-up: a person's move back is a follow-up too", [round_of(tid, n).get("pr_number") for n in (2, 3)]
          == [number, number], ag.runs(tid))
    ag.move(tid, a.back)
    before = {r.get("id") for r in ag.runs(tid)}
    ag.move(tid, a.step)
    check("cap: after three rounds the next move queues none, and a person decides", not round_of(tid, 4)
          and {r.get("id") for r in ag.runs(tid)} == before
          and logged(tid, f"AI coding run skipped: PR #{number} has had 3 follow-ups, so a person decides"),
          (ag.runs(tid), ag.task_log(tid)))
    check("  and the pull request still has its two commits", commits_on(branch) == 2 and len(made_pulls()) == count)


def skip_suite(b):
    """Why a move queues nothing, or a queued run never starts. Ends with the day's tokens used up."""
    wg.TOKEN = b.session
    bare = mg.project("No repository")
    t = land(b, "Nowhere to work", "plan-and-read", bare)
    check("skip: no repository", ag.runs(t) == [] and logged(t, "AI coding run skipped: no repository"), ag.task_log(t))
    # Two repositories and no main one: a run would have to guess (#222).
    first, second = (walker("AddRepo", {"full_name": name, "project_id": bare}).get("id", "") for name in ("ci-org/a-first", REPO))
    t = land(b, "Which one", "plan-and-read", bare)
    check("skip: two repositories and no main one", bool(first and second) and ag.runs(t) == []
          and logged(t, "AI coding run skipped: the project has no main repository"), ag.task_log(t))
    walker("SetMainRepo", {"project_id": bare, "repo_id": second})
    t = land(b, "The main one", "plan-and-read", bare)
    run = ended(t)
    check("run: with a main repository named, it works there", run.get("pr_repo") == REPO and run.get("status") == "done", run)
    walker("AddRepo", {"full_name": REPO, "project_id": b.pid})
    # What a workspace that had a key with AI off finds after #222: its key, and nothing running.
    walker("RemoveProviderKey", {"provider": "anthropic"})
    t = land(b, "No key", "plan-and-read")
    check("start: with no key a landing queues nothing and says nothing", quiet(t) and started() is False, ag.task_log(t))
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": KEY})
    t = land(b, "Not started", "plan-and-read")
    check("start: a key on its own starts nothing until a person says so", quiet(t) and started() is False
          and key_row().get("connected") is True, ag.task_log(t))
    said = walker("StartAgents")
    check("start: Start agents starts them on the key that is there", said.get("ok") is True and started() is True
          and key_row().get("key_last") == KEY[-4:], said)
    check("  and what landed before gets no run", quiet(t), ag.task_log(t))
    t = land(b, "Started", "plan-and-read")
    run = ended(t)
    check("  and the next landing runs, with no switch to turn on", run.get("status") == "done", run)

    t = land(b, "Dies", "die")
    run = ended(t)
    check("failure: an agent that dies fails its run, which is not tried again", run.get("status") == "failed"
          and run.get("attempts") == 1 and bool(run.get("error")), run)
    check("  and the log says why", logged(t, "AI coding run failed · "), ag.task_log(t))
    again = walker("RetryRun", {"run_id": run["id"]})
    until(lambda: coding(t).get("attempts") == 2 and coding(t).get("status") == "failed", 60)
    check("failure: a person's retry is the next attempt of the same run", again.get("ok") is True
          and coding(t).get("id") == run["id"] and coding(t).get("attempts") == 2
          and coding(t).get("status") == "failed", coding(t))

    walker("SaveAiLimits", {"default_model": b.setup["model"], "daily_tokens": 1000})
    t = land(b, "Over the budget", "plan-and-read")
    check("skip: the day's tokens are used up", ag.runs(t) == []
          and logged(t, "AI coding run skipped: today's tokens are used"), ag.task_log(t))


def commit_suite(a):
    """A pull request's fresh commit queues nothing: only a move queues a run, and reviews are gone (#195)."""
    wg.TOKEN = a.session

    def pr_event(action, head):
        ag.stub("/_stub/pulls", {"pulls": [{"repo": REPO, "number": 31, "head_sha": head}]})
        wg.push("pull_request", {
            "action": action, "installation": {"id": INST}, "repository": {"full_name": REPO},
            "sender": {"login": "octocat", "type": "User"},
            "pull_request": {"number": 31, "state": "open", "body": "Closes #30", "labels": [], "head": {"sha": head},
                             "html_url": f"https://github.com/{REPO}/pull/31", "updated_at": wg.iso(), "merged_at": None}})

    walker("SetRepoAutoSync", {"repo_id": a.repo, "enabled": True})
    walker("SyncGithub", {})
    both = next((r["id"] for r in wg.tasks_all() if r.get("gh_issue_number") == 30), "")
    pr_event("opened", "sha-31a")
    check("commit: the imported issue's task links its pull request",
          walker("GetTask", {"task_id": both}).get("pr_number") == 31)
    ag.move(both, a.step)
    rows = ag.settle(both, 1)
    check("commit: a move onto the agent's step runs the coding run alone",
          [(r.get("kind"), r.get("status")) for r in rows] == [("implement", "done")], rows)
    time.sleep(1)  # a delivery is dropped unless it is newer than the last one, to the second
    pr_event("synchronize", "sha-31b")
    check("commit: a fresh commit queues nothing", len(ag.runs(both)) == 1
          and not any("New commits" in x for x in ag.task_log(both)), (ag.runs(both), ag.task_log(both)))


def token_suite(a, b, run, tid, mate):
    """A live run's two tokens: the bridge's opens the run API, the agent's opens /mcp for its own task."""
    held = tokens(run)
    bridge, agent = held["bridge"], held["agent"]
    digests = [hashlib.sha256(t.encode()).hexdigest() for t in (bridge, agent)]
    for who, session in (("its own workspace", a.session), ("the second workspace", b.session)):
        wg.TOKEN = session
        said = b"".join(wg.spawn(n, body)[2] for n, body in (
            ("ListRuns", {"task_id": tid}), ("ListAgentRuns", {}), ("ListRunEvents", {"run_id": run["id"]}),
            ("ListAccessTokens", {}), ("ListAgents", {}), ("ListAiKeys", {}))).decode()
        check(f"tokens: no reply to {who} carries one, or the key",
              not [s for s in (bridge, agent, *digests, "flr_", KEY) if s in said], said)
    wg.TOKEN = a.session

    was = run["seq"]
    sent = {"attempt": 1, "events": [{"seq": was + 1, "kind": "message", "body": "Sent "},
                                     {"seq": was + 2, "kind": "message", "body": "by the gate"}]}
    first, second = run_api(bridge, "sync", sent), run_api(bridge, "sync", sent)
    check("run API: the same sync sent twice is stored once", first[0] == second[0] == 200
          and first[1].get("stored") == second[1].get("stored") == was + 2
          and [e["body"] for e in events(run, was)] == ["Sent ", "by the gate"], (first, second, events(run, was)))
    stale = [run_api(bridge, "sync", {"attempt": 2, "events": [{"seq": was + 3, "kind": "message", "body": "Late"}]}),
             run_api(bridge, "result", {"attempt": 2, "stop": "end_turn"})]
    check("run API: another attempt's calls are stale and change nothing", [s[0] for s in stale] == [409, 409]
          and coding(tid).get("seq") == was + 2 and coding(tid).get("status") == "running", stale)

    refused = [run_api(agent, "sync", {"attempt": 1}), run_api(agent, "result", {"attempt": 1, "stop": "end_turn"})]
    check("tokens: the agent's is refused on the run API", [r[0] for r in refused] == [401, 401], refused)
    check("tokens: the bridge's is refused on /mcp", mg.rpc(bridge, "tools/list")[0] == 401)
    wg.TOKEN = agent
    status, reports, _ = wg.spawn("ListTasks")
    wg.TOKEN = a.session
    check("tokens: neither is a session", status == 401 and reports == [], (status, reports))

    _, _, said = mg.rpc(agent, "tools/list")
    names = [t["name"] for t in (said.get("result") or {}).get("tools", [])]
    check("mcp: the agent is offered the reading tools and four that write", names == mg.READS + RUN_WRITES, names)
    failed, said = mg.tool(agent, "add_checklist_item", {"task_id": tid, "text": "Cover it"})
    check("mcp: it writes its own task", not failed
          and [i["text"] for i in walker("GetTask", {"task_id": tid}).get("checklist", [])] == ["Cover it"], said)
    untouched, total = walker("GetTask", {"task_id": mate}), walker("ListTasks", {"scope": "all"}).get("total")
    tries = [mg.tool(agent, n, args) for n, args in (
        ("update_task", {"task_id": mate, "title": "Taken"}), ("add_checklist_item", {"task_id": mate, "text": "Taken"}),
        ("create_task", {"title": "Taken"}), ("move_task", {"task_id": tid, "step_id": a.back}))]
    check("mcp: another task, a new task and a move are refused", [t[0] for t in tries] == [True] * 4
          and "only its own task" in tries[0][1] and "may not use move_task" in tries[3][1], tries)
    check("  and nothing of it was written", walker("GetTask", {"task_id": mate}) == untouched
          and walker("GetTask", {"task_id": tid}).get("step_id") == a.step
          and walker("ListTasks", {"scope": "all"}).get("total") == total, untouched)
    wg.TOKEN = b.session
    foreign = walker("CreateTask", {"title": "Out of reach", "project_id": b.pid, "step_id": b.back})["id"]
    wg.TOKEN = a.session
    check("mcp: another workspace's task is not there", mg.tool(agent, "get_task", {"task_id": foreign})
          == (True, "No task with that id in this workspace."))
    other = wg.project()
    hidden = walker("CreateTask", {"title": "In another project", "project_id": other, "step_id": a.back})["id"]
    own = walker("GetTask", {"task_id": tid}).get("project_id")
    reads = [mg.tool(agent, n, args) for n, args in (
        ("get_task", {"task_id": hidden}), ("list_tasks", {"project_id": other}),
        ("get_board", {"project_id": other}), ("get_flow_line", {"project_id": other}))]
    check("mcp: another project's task, list, board and flow line are refused",
          [r[0] for r in reads] == [True] * 4 and all("only its own task's project" in r[1] for r in reads), reads)
    seen = [mg.tool(agent, n, args) for n, args in (
        ("get_workspace", {}), ("list_tasks", {"scope": "all"}), ("get_task", {"task_id": mate}))]
    check("  its workspace lists its own project alone, and its lists and tasks are that project's",
          not any(r[0] for r in seen) and [p["id"] for p in seen[0][1].get("projects", [])] == [own]
          and seen[0][1].get("default_project_id") == own
          and {t["project_id"] for t in seen[1][1].get("tasks", [])} == {own}
          and (seen[2][1].get("task") or {}).get("id") == mate, seen)

    asked = walker("CancelRun", {"run_id": run["id"]})
    check("cancel: a running run is asked to stop", (asked.get("run") or {}).get("status") == "running"
          and (asked.get("run") or {}).get("cancel") is True, asked)
    check("  and its agent is shut out at once", mg.rpc(agent, "tools/list")[0] == 401)
    done = ended(tid)
    check("  it ends cancelled, and its sandbox is gone", done.get("status") == "cancelled" and gone(done)
          and ag.ai_state(tid) == "", done)
    check("  and the bridge's token opens nothing", run_api(bridge, "sync", {"attempt": 1})[0] == 401)


def slots_suite(a, b):
    """Two runs at once, what waits behind them, and the token checks on one that is running. Answers
    the task of the run it leaves going, the one that started last."""
    tids = [land(a, f"Long {n}", "never-finish") for n in range(4)]

    def by(status):
        return [t for t in tids if coding(t).get("status") == status]

    until(lambda: len(by("running")) == 2)
    running, waiting = by("running"), by("queued")
    if not check("slots: two run and the others wait", len(running) == len(waiting) == 2, [coding(t) for t in tids]):
        return tids[-1]
    dropped = walker("CancelRun", {"run_id": coding(waiting[1]).get("id", "")})
    check("cancel: a run that waits ends at once", (dropped.get("run") or {}).get("status") == "cancelled"
          and ag.ai_state(waiting[1]) == "", dropped)
    run = going(running[0])
    check("slots: the one behind them still waits", coding(waiting[0]).get("status") == "queued", coding(waiting[0]))
    token_suite(a, b, run, running[0], waiting[1])
    third = going(waiting[0])
    check("slots: the next one starts in the free place", third.get("status") == "running", third)
    orphan = going(running[1])
    walker("DeleteTask", {"task_id": running[1]})

    def line():
        rows = walker("ListAgentRuns", {"page_size": 50}).get("rows", [])
        return next((r for r in rows if r["id"] == orphan["id"]), {})

    until(lambda: line().get("status") in ag.SETTLED)
    check("cancel: deleting its task ends a run", line().get("status") == "cancelled" and gone(orphan), line())
    return waiting[0]


def restart_suite(a, live):
    """A run outlives the server it was started by. Then a killed sandbox, one killed while it waits,
    and the time limit, on the new server's shorter ones. Its lease lapses before an ask runs out."""
    run = going(live)
    check("restart: the server comes back", serve(**with_host(
        FLOWLINE_RUN_SECONDS="20", FLOWLINE_RUN_LEASE_SECONDS="16", FLOWLINE_RUN_ASK_SECONDS="40")))
    check("restart: the run and its bridge went on", coding(live).get("status") == "running"
          and coding(live).get("attempts") == 1 and len(bridges(sandbox(run))) == 1, coding(live))
    walker("CancelRun", {"run_id": run["id"]})
    done = ended(live, 40)
    check("  and the new server settles it and clears its sandbox", done.get("status") == "cancelled" and gone(run), done)

    t = land(a, "Killed while it asks", "ask-to-edit")
    held = to_push(t)
    kill_bridges(sandbox(held))
    again = until(lambda: coding(t).get("attempts") == 2 and coding(t).get("ask", {}).get("ref") == "call_1"
                  and coding(t), 90)
    check("lost: a run whose sandbox was killed while it waits is tried again, its ask cleared",
          bool(again) and again.get("status") == "waiting" and held.get("ask", {}).get("ref") == "push"
          and gone(held, 1), coding(t))
    check("  from a fresh clone, with none of the first attempt's edit", (again or {}).get("ask", {}).get("body")
          == "--- calc.py\n+++ calc.py\n-def add(a, b):\n+def add(a, b):\n+edited", again)
    walker("CancelRun", {"run_id": held["id"]})
    done = ended(t)
    check("  and a cancel then ends it", done.get("status") == "cancelled" and gone(held, 2), done)

    t = land(a, "Killed once", "never-finish")
    run = going(t)
    first = tokens(run)
    kill_bridges(sandbox(run))
    again = going(t, 2)
    check("lost: a run whose sandbox was killed is tried again", again.get("status") == "running"
          and again.get("attempts") == 2, again)
    check("  with tokens of its own, the first ones void", mg.rpc(first["agent"], "tools/list")[0] == 401
          and run_api(first["bridge"], "sync", {"attempt": 1})[0] == 401
          and mg.rpc(tokens(again, 2)["agent"], "tools/list")[0] == 200)
    check("  nothing is left of the first sandbox", gone(run, 1), sandbox(run, 1))
    done = ended(t)
    check("limit: a run past its time ends failed, and says so", done.get("status") == "failed"
          and done.get("attempts") == 2 and "time limit" in done.get("error", "") and gone(run, 2), done)
    rows = events(done)
    check("lost: both attempts' events are kept, each in its place", {e["attempt"] for e in rows} == {1, 2}
          and [e["attempt"] for e in rows] == sorted(e["attempt"] for e in rows)
          and len({e["first_seq"] for e in rows}) == len(rows), rows)


def limits_suite(a, b):
    """The limits of one attempt, then the server's limit on sandboxes, on a server with small ones."""
    check("limits: the server comes back with small limits", serve(**with_host(
        FLOWLINE_RUN_STEPS="40", FLOWLINE_RUN_COST_CENTS="25", FLOWLINE_RUN_EVENTS="12",
        FLOWLINE_RUN_LEASE_SECONDS="10", FLOWLINE_SANDBOXES_AT_ONCE="1")))
    wg.TOKEN = a.session
    t = land(a, "Busy", "many-steps")
    run = ended(t)
    words = "Stopped at its step limit of 40 steps."
    notes = [e["title"] for e in events(run) if e["kind"] == "notice"]
    check("limits: a run past its steps ends failed, and its card, its log and its last notice say so",
          run.get("status") == "failed" and run.get("error") == words and run.get("steps", 0) > 40
          and logged(t, "AI coding run failed · " + words) and notes[-1:] == [words], (run, notes))
    check("  held to the limits it was claimed with", run.get("limits") == {"seconds": 1800, "steps": 40, "cost_cents": 25}
          and run.get("attempts") == 1 and gone(run), run)
    rows = events(run)
    cut = [e["title"] for e in rows].index("Too many steps to show. The rest is left out.") if rows else -1
    check("events: the run keeps the job's number of rows, then notices only", 0 < cut <= 12
          and {e["kind"] for e in rows[cut:]} == {"notice"} and len(rows) < 12 + 10, rows)

    run = ended(land(a, "Dear", "over-budget"))
    check("limits: Claude stops itself at the cost limit it was given, and Flowline names it",
          run.get("status") == "failed" and run.get("error") == "Stopped at its cost limit of $0.25."
          and run.get("cost_usd") == 0.26, run)

    walker("UseAgent", {"runner": "codex", "api_key": OPENAI, "agent_id": a.agent})
    run = ended(land(a, "Busy on Codex", "many-steps"))
    check("limits: Codex, which tells no cost, is held by its steps and has no cost limit",
          (run.get("status"), run.get("agent"), run.get("error")) == ("failed", "codex", words)
          and (run.get("limits") or {}).get("cost_cents") == 0 and run.get("cost_usd") == 0, run)
    walker("UseAgent", {"runner": "claude", "api_key": KEY, "agent_id": a.agent})
    add_agent(a)

    t = land(a, "Flooded", "never-finish")
    run = going(t)
    held = tokens(run)
    before = len(events(run))
    flood = [{"seq": 50000 + n, "kind": "message", "ref": "m" + str(n), "body": "x"} for n in range(30)]
    status, said = run_api(held["bridge"], "sync", {"attempt": 1, "events": flood})
    check("events: a sync past the cap makes no new row but takes its numbers", status == 200
          and said.get("stored") == 50029 and before < 12 and len(events(run)) == 12, (said, events(run)))
    run_api(held["bridge"], "sync", {"attempt": 1, "events": [{"seq": 60000, "kind": "notice", "title": "Told"}]})
    check("  while a notice still lands", [e["title"] for e in events(run)][-1:] == ["Told"], events(run))
    run_api(held["bridge"], "sync", {"attempt": 1, "events": [], "usage": {"steps": 999}})
    done = ended(t, 40)
    check("limits: a bridge that goes on past a limit is failed by Flowline a lease later",
          done.get("status") == "failed" and done.get("error") == words and gone(done), done)

    tids = [land(a, f"One at a time {n}", "never-finish") for n in range(2)]
    wg.TOKEN = b.session
    theirs = land(b, "Their turn", "never-finish")
    every = [(a, t) for t in tids] + [(b, theirs)]

    def up():
        found = []
        for w, t in every:
            wg.TOKEN = w.session
            if coding(t).get("status") == "running":
                found.append(t)
        return found

    first = until(lambda: up() if len(up()) == 1 else [], 60)
    time.sleep(6)
    check("server: with room for one sandbox one run starts, though its workspace has room for two",
          len(first) == 1 and len(up()) == 1, first)
    owner = a if first and first[0] in tids else b
    wg.TOKEN = owner.session
    walker("CancelRun", {"run_id": coding(first[0]).get("id", "") if first else ""})
    after = until(lambda: [t for t in up() if t not in first], 60)
    check("server: the next one is the other workspace's, which waited longest", len(after) == 1
          and (after[0] == theirs) == (owner is a), (first, after))
    for w, t in every:
        wg.TOKEN = w.session
        walker("CancelRun", {"run_id": coding(t).get("id", "")})
    for w, t in every:
        wg.TOKEN = w.session
        ended(t)
    wg.TOKEN = a.session


def chat_suite(a, b):
    """A chat runs on the same lane as a coding run, in a sandbox of its own, with a key and the agents not started."""
    wg.TOKEN = a.session
    walker("RemoveProviderKey", {"provider": "anthropic"})
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": KEY})
    asked = walker("StartChat", {"text": "What is here? scenario: count", "project_id": a.pid})
    chat = asked.get("chat") or {}
    cid, box = chat.get("id", ""), {"id": chat.get("id", "")}
    check("chat: a message starts a chat, with the agents not started", asked.get("ok") is True and cid
          and started() is False and chat.get("status") == "queued" and chat.get("project_id") == a.pid
          and [x["n"] for x in chat.get("asks", [])] == [1] and chat.get("title") == "What is here? scenario: count",
          asked)
    first = heard(cid, 1)
    check("chat: the agent answers it", said(first) == ["Prompt 1 of this session."]
          and turns(first) == {"1": "end_turn"}, first)
    walker("SendChat", {"chat_id": cid, "text": "And now? scenario: count"})
    second = heard(cid, 2)
    check("chat: a second message goes to the same session", said(second)[-1:] == ["Prompt 2 of this session."]
          and turns(second) == {"1": "end_turn", "2": "end_turn"}, second)
    check("  in the one sandbox it started", os.path.exists(sandbox(box, 1)) and not os.path.exists(sandbox(box, 2)))

    held = tokens(box, 1)
    check("chat: its sandbox holds a bridge token and a chat token", sorted(held) == ["bridge", "chat"], sorted(held))
    _, _, listed = mg.rpc(held.get("chat", ""), "tools/list")
    names = [t["name"] for t in (listed.get("result") or {}).get("tools", [])]
    check("mcp: the chat token is offered the reading tools and three that write", names == mg.READS + CHAT_WRITES, names)
    total = walker("ListTasks", {"scope": "all"}).get("total")
    tries = [mg.tool(held.get("chat", ""), "create_task", {"title": "From the chat", "project_id": a.pid}),
             mg.tool(held.get("chat", ""), "list_tasks", {})]
    check("mcp: it reads, and between messages a write is refused", tries[0][0] is True and tries[1][0] is False
          and walker("ListTasks", {"scope": "all"}).get("total") == total, tries)
    check("tokens: the chat's is refused on the run API and the bridge's on /mcp",
          run_api(held.get("chat", ""), "sync", {"attempt": 1})[0] == 401
          and mg.rpc(held.get("bridge", ""), "tools/list")[0] == 401)
    walker("SendChat", {"chat_id": cid, "text": "Look around. scenario: read-workspace"})
    third = heard(cid, 3)
    check("chat: its agent reads through Flowline's tools and cannot rename a task",
          said(third)[-1:] == ["Tools: " + ", ".join(sorted(mg.READS + CHAT_WRITES)) + ". Write: refused."], said(third))
    walker("SendChat", {"chat_id": cid, "text": "Add it and move it to Ready. scenario: make-and-move"})
    asked_for = heard(cid, 4)
    rows = walker("ListTasks", {"scope": "all", "q": "Asked for in the chat"}).get("rows") or []
    ready = next((s["id"] for s in ag.reports("GetFlowLine")[0] if s["name"] == "Ready"), "none")
    check("chat: asked to, its agent creates a task and moves it to Ready", said(asked_for)[-1:] == ["First: no. Moved: yes."]
          and [r["step_id"] for r in rows] == [ready], (said(asked_for), rows))
    narrow = next((t for t in listed["result"]["tools"] if t["name"] == "update_task"), {})
    check("  setting the due date Ready needs, which with the pull request link is all it may set",
          bool(rows) and rows[0]["due_date"] == "2027-01-15"
          and sorted(narrow["inputSchema"]["properties"]) == ["due_date", "pr_link", "task_id"], (rows, narrow))
    after = mg.tool(held.get("chat", ""), "move_task", {"task_id": rows[0]["id"] if rows else "", "step_id": ready})
    check("  and once it has answered, its token moves nothing", after[0] is True, after)

    walker("SendChat", {"chat_id": cid, "text": "Take your time. scenario: never-finish"})
    until(lambda: any(r["kind"] == "step" for r in chat_page(cid, asked_for.get("last_seq", 0)).get("rows", [])))
    busy = walker("SendChat", {"chat_id": cid, "text": "Hello?"})
    check("chat: a message while it answers is refused", busy.get("error") == "busy", busy)
    mine = {"task_id": rows[0]["id"] if rows else "", "step_id": ready}
    live = mg.tool(held.get("chat", ""), "move_task", mine)
    walker("StopChat", {"chat_id": cid})
    late = mg.tool(held.get("chat", ""), "move_task", mine)
    check("chat: its token moves a task while it answers, and not once Stop is pressed",
          live[0] is False and late[0] is True, (live, late))
    fourth = heard(cid, 5)
    check("chat: Stop ends the answer and keeps the session", turns(fourth).get("5") == "cancelled"
          and chat_of(cid).get("status") == "running" and os.path.exists(sandbox(box, 1)), (turns(fourth), chat_of(cid)))

    wg.TOKEN = b.session
    refused = [walker(n, {"chat_id": cid, **({"text": "Hi"} if n == "SendChat" else {})})
               for n in ("SendChat", "StopChat", "ListChatEvents")]
    check("isolation: the second workspace can send to, stop and read nothing of the chat",
          [r.get("error") for r in refused] == ["not_found"] * 3 and chats() == [], refused)
    wg.TOKEN = a.session

    until(lambda: chat_of(cid).get("status") == "idle", IDLE + 30)
    check("idle: with nothing to answer, its sandbox stops", chat_of(cid).get("status") == "idle" and gone(box, 1),
          chat_of(cid))
    check("  and its tokens with it", mg.rpc(held.get("chat", ""), "tools/list")[0] == 401)
    walker("SendChat", {"chat_id": cid, "text": "Still there? scenario: tell-prompt"})
    fifth = heard(cid, 6)
    told = (said(fifth) or [""])[-1]
    check("idle: the next message starts a new session, told the conversation so far",
          "What is here?" in told and "Prompt 2 of this session." in told and told.rstrip().endswith("Still there? scenario: tell-prompt")
          and os.path.exists(sandbox(box, 2)), told)

    bare = wg.project()
    check("repo: a chat with the repository on a project with none is refused",
          walker("StartChat", {"text": "Read it", "project_id": bare, "with_repo": True}).get("error") == "no_repo")
    asked = walker("StartChat", {"text": "Read it. scenario: plan-and-read", "project_id": a.pid, "with_repo": True})
    rid = (asked.get("chat") or {}).get("id", "")
    page = heard(rid, 1)
    reads = [(r["title"], r["status"]) for r in page.get("rows", []) if r["kind"] == "step"]
    check("repo: a chat with the repository reads a copy of it", (asked.get("chat") or {}).get("repo") == REPO
          and reads == [("Read README.md", "completed"), ("Read calc.py", "completed")],
          (reads, {k: v for k, v in page.get("chat", {}).items() if k in ("status", "answered", "error")}))
    check("  and took the place of the one that had answered", chat_of(cid).get("status") == "idle" and gone(box, 2),
          chat_of(cid))

    nxt = (walker("StartChat", {"text": "Next. scenario: count", "project_id": a.pid}).get("chat") or {}).get("id", "")
    heard(nxt, 1)
    check("chats: one sandbox a workspace, handed to the chat that waits", chat_of(rid).get("status") == "idle"
          and chat_of(nxt).get("status") == "running", (chat_of(rid), chat_of(nxt)))
    made = [nxt]
    for n in range(19):
        got = walker("StartChat", {"text": f"Chat {n}", "project_id": a.pid}).get("chat") or {}
        made.append(got.get("id", ""))
        walker("StopChat", {"chat_id": got.get("id", "")})
    kept = [c["id"] for c in chats()]
    check("chats: a workspace keeps its newest 20", len(kept) == 20 and set(kept) == set(made), (len(kept), kept[:3]))
    check("  and an older one is gone with its events", chat_page(cid).get("error") == "not_found", chat_page(cid))
    walker("StartAgents")


def codex_suite(a, b):
    """The second coding agent: one role on Codex while the others stay on Claude, then its key gone and refused."""
    wg.TOKEN = a.session
    step = ag.flow_steps()["Design"]["id"]
    other = next(x for x in ag.agents() if step in x["steps"])
    said = walker("UseAgent", {"runner": "codex", "api_key": OPENAI, "agent_id": other["id"]})
    check("codex: one role is given Codex and its key", said.get("roles") == 1 and started() is True, said)

    def put(title, scenario, where):
        made = walker("CreateTask", {"title": title, "project_id": a.pid, "step_id": a.back, "notes": "scenario: " + scenario})
        ag.move(made["id"], where)
        return made["id"]

    theirs, own = put("On Codex", "tell-surroundings", step), put("On Claude", "tell-surroundings", a.step)
    runs = {"codex": ended(theirs), "claude": ended(own)}
    seen = {k: json.loads(r.get("summary") or "{}") for k, r in runs.items()}
    check("codex: at the same time that role's run is on Codex and another role's on Claude",
          {k: (r.get("status"), r.get("agent"), seen[k].get("agent")) for k, r in runs.items()}
          == {k: ("done", k, k) for k in runs}, runs)
    check("codex: its key reaches it over the protocol and is in no setting of its", "ANTHROPIC_API_KEY" not in seen["codex"]["env"]
          and not [n for n in seen["codex"]["env"] if "KEY" in n], seen["codex"])
    check("codex: it runs in the one mode that works in a sandbox, on its default model",
          seen["codex"]["mode"] == "agent-full-access" and seen["codex"]["config"] == "", seen["codex"])
    check("run: Design's checkout is read only, and Building's is its agent's to write apart from .git",
          [int(m, 8) & 0o022 for m in seen["codex"]["work"] + seen["codex"]["git"]] == [0] * 4
          and [int(m, 8) & 0o020 for m in seen["claude"]["work"]] == [0o020] * 2
          and [int(m, 8) & 0o022 for m in seen["claude"]["git"]] == [0] * 2, seen)
    check("codex: what the run used counts on the same day's tokens", runs["codex"].get("tokens_in") == 4310, runs["codex"])
    mine = next(x for x in ag.agents() if x["id"] == other["id"])
    walker("SaveAgent", {**{k: mine[k] for k in ("role_id", "steps", "duties", "prompt", "commands", "repo_id")},
                         "agent_id": mine["id"], "rules": "", "model": "openai:gpt-6.2-sol"})
    seen = json.loads(ended(put("On a model", "tell-surroundings", step)).get("summary") or "{}")
    check("codex: a model picked for it goes in its settings", json.loads(seen.get("config") or "{}")
          == {"model": "gpt-6.2-sol"}, seen)

    held, going_on = put("Cut off", "never-finish", step), put("Goes on", "never-finish", a.step)
    going(held), going(going_on)
    walker("RemoveProviderKey", {"provider": "openai"})
    done = ended(held)
    check("codex: with its key gone its runs stop, and the others go on", done.get("status") == "cancelled" and gone(done)
          and coding(going_on).get("status") == "running" and started() is True, (done, coding(going_on)))
    walker("CancelRun", {"run_id": coding(going_on).get("id", "")})
    ended(going_on)
    t = put("No key for it", "plan-and-read", step)
    check("  and a landing on its step queues nothing, and says why", ag.runs(t) == []
          and logged(t, "AI coding run skipped: no OpenAI key is saved"), ag.task_log(t))

    walker("UseAgent", {"runner": "codex", "api_key": "sk-proj-refused-0123456789", "agent_id": other["id"]})
    run = ended(put("Turned away", "plan-and-read", step))
    check("codex: a key OpenAI refuses fails its run once, and only that key is marked", run.get("status") == "failed"
          and "could not sign in" in run.get("error", "") and run.get("attempts") == 1
          and bool(key_row("openai").get("refused_at")) and key_row().get("refused_at") == "", (run, key_row("openai")))
    t = put("After it", "plan-and-read", step)
    check("  so the next landing on it queues nothing, and the other roles still run", ag.runs(t) == []
          and logged(t, "AI coding run skipped: OpenAI refused the key")
          and ended(put("Still on Claude", "plan-and-read", a.step)).get("status") == "done", ag.task_log(t))

    walker("RemoveProviderKey", {"provider": "anthropic"})
    check("start: with one key left the agents are still started", started() is True, key_row("openai"))
    said = walker("StartAgents", {"runner": "codex", "api_key": OPENAI})
    check("start: Start agents on Codex puts every role on it", said.get("ok") is True
          and {(x["runner"], x["model"]) for x in ag.agents()} == {("codex", "openai:")}, ag.agents())
    run = ended(put("All on Codex", "plan-and-read", a.step))
    check("  and Building's run is Codex's", (run.get("status"), run.get("agent")) == ("done", "codex"), run)
    t = put("Codex at the push", "build-then-review", a.step)
    held = asking(t, "push")
    asked = held.get("ask") or {}
    check("codex: it edits without asking, and the run waits at the push with the whole diff",
          held.get("agent") == "codex" and asked.get("tool") == "push" and told_agent(held) == []
          and asked.get("body") == "--- calc.py\n+++ calc.py\n@@ -1 +1,2 @@\n def add(a, b):\n+edited", held)
    answer(held, "keep")
    done = ended(t)
    check("  and a person's no keeps its change in the sandbox", done.get("status") == "done"
          and done.get("pushed") is False and made_pulls(held.get("branch")) == []
          and logged(t, "AI coding run · 1 file changed, not pushed: a person said no"), done)
    asked = walker("StartChat", {"text": "Hello", "project_id": a.pid})
    check("chat: with no Anthropic key it is refused, and says it runs on Claude", asked.get("error") == "no_key"
          and "Claude" in asked.get("message", "") and "Anthropic" in asked.get("message", ""), asked)
    check("  and the workspace read says so to every page", walker("GetWorkspace").get("chat_needs_key") is True)
    walker("UseAgent", {"runner": "claude", "api_key": KEY})
    check("  until there is an Anthropic key", walker("GetWorkspace").get("chat_needs_key") is False)
    walker("RemoveProviderKey", {"provider": "anthropic"})
    check("start: a key that no role runs on keeps nothing started", started() is False
          and key_row("openai").get("connected") is True, key_row("openai"))
    walker("StartAgents", {"api_key": KEY})
    add_agent(a)
    wg.TOKEN = b.session
    check("isolation: the second workspace never left Claude", {x["runner"] for x in ag.agents()} == {"claude"}
          and key_row("openai").get("connected") is False, ag.agents())


def minted(**want):
    """The repository tokens the stub gave, with these fields."""
    return [m for m in wg.stub_state().get("minted", []) if all(m.get(k) == v for k, v in want.items())]


def contents():
    return walker("GithubStatus").get("contents")


def repo_suite(a, b):
    """A private repository clones with a token for it alone, never the installation's."""
    wg.TOKEN = a.session
    check("token: the chat with the repository got a read token for it alone",
          any(m["repositories"] == ["coding"] for m in minted(installation=INST, contents="read")), minted())
    ag.stub("/_stub/git", {"full_name": SECRET, "files": {"README.md": "# Secret\n", "calc.py": "x = 1\n"},
                           "private": True})
    hidden = mg.project("Private")
    walker("AddRepo", {"full_name": SECRET, "project_id": hidden})
    seen = walker("GithubStatus")
    check("token: connecting kept what the installation accepted", seen.get("contents") == "write"
          and seen.get("sandbox_ready") is True, seen)
    t = land(a, "Read the secret", "plan-and-read", hidden)
    run = ended(t)
    given = minted(installation=INST, repositories=["secret"], contents="write")
    check("token: a private repository clones, the run that may edit with a write token for it alone",
          run.get("status") == "done" and len(given) >= 1, (run, given))
    check("  and git sent that token to clone it", {"repo": SECRET, "token": given[0]["token"] if given else "-"}
          in wg.stub_state().get("git_auth", []), wg.stub_state().get("git_auth"))

    wg.TOKEN = b.session
    # The skip suite used up its day; the key suite sets the budget again anyway.
    walker("SaveAiLimits", {"default_model": "", "daily_tokens": 500000})
    theirs = mg.project("Not connected")
    walker("AddRepo", {"full_name": SECRET, "project_id": theirs})
    lost = ended(land(b, "No way in", "plan-and-read", theirs))
    check("token: a workspace with no GitHub cannot clone it", lost.get("status") == "failed"
          and "it is private, or there is no such repository" in lost.get("error", ""), lost)

    wg.TOKEN = a.session
    before = len(minted(installation=INST, repositories=["secret"], contents="write"))
    t = land(a, "Stay a while", "never-finish", hidden)
    run = going(t)
    log = os.path.join(sandbox(run), "bridge.log")
    came = until(lambda: os.path.exists(log) and "a fresh token for the repository came" in open(log).read(), 30)
    given = minted(installation=INST, repositories=["secret"], contents="write")[before:]
    check("token: a run past the token's age asks for a fresh one, and its bridge has it", came
          and len(given) == 2 and given[0]["token"] != given[1]["token"], given)
    held = json.load(open(os.path.join(sandbox(run), "job.json")))["repo"]
    check("  and the job file held the first, never the installation's", bool(given)
          and held.get("clone_token") == given[0]["token"] and "stub-install-token" not in json.dumps(held), held)
    _, _, raw = wg.spawn("ListRuns", {"task_id": t})
    shown = [raw.decode(), json.dumps(events(coding(t))), json.dumps(ag.task_log(t)), open(log).read()]
    check("  and no report, event, log line or bridge line carries a token",
          not any(m["token"] in s for m in minted() for s in shown), [s[:200] for s in shown])
    walker("CancelRun", {"run_id": run["id"]})
    check("  and the run still cancels", ended(t).get("status") == "cancelled", coding(t))

    ag.stub("/_stub/contents", {"installation": INST, "contents": "read"})
    t = land(a, "Not accepted", "plan-and-read", hidden)
    run = ended(t)
    check("token: a write token GitHub refuses skips the run, with the reason", run.get("status") == "skipped"
          and run.get("error") == "GitHub has not been given the Contents permission." and run.get("attempts") == 1, run)
    time.sleep(6)
    check("  and it is not tried again", coding(t).get("status") == "skipped" and coding(t).get("attempts") == 1
          and contents() == "read", (coding(t), contents()))
    t = land(a, "Still not accepted", "plan-and-read", hidden)
    check("  and the next move says why and queues nothing", ag.runs(t) == []
          and logged(t, "AI coding run skipped: GitHub has not been given the Contents permission"), ag.task_log(t))
    ag.stub("/_stub/contents", {"installation": INST, "contents": "write"})
    wg.push("installation", {"action": "new_permissions_accepted", "sender": {"login": "octocat", "type": "User"},
                             "installation": {"id": INST, "permissions": {"contents": "write", "issues": "write"}}})
    check("token: accepting it on GitHub reaches the workspace", contents() == "write", contents())
    run = ended(land(a, "Accepted", "plan-and-read", hidden))
    check("  and the next move runs", run.get("status") == "done", run)

    walker("AddRepo", {"full_name": "gate-org/renamed", "project_id": hidden})
    walker("SetMainRepo", {"project_id": hidden, "repo_id": next(
        (r["id"] for r in walker("GetWorkspace").get("repos", []) if r["full_name"] == "gate-org/renamed"), "")})
    run = ended(land(a, "Moved away", "plan-and-read", hidden))
    check("token: a repository the installation does not hold is skipped, and says so", run.get("status") == "skipped"
          and "not in the App's installation, or it was renamed or moved" in run.get("error", "")
          and contents() == "write", (run, contents()))


def key_suite(a, b):
    """What stops the agents: the day's tokens, a key taken away and a key Anthropic refuses."""
    wg.TOKEN = b.session
    limits = {"default_model": "", "daily_tokens": 500000}
    walker("SaveAiLimits", limits)

    def held(*names):
        tids = [land(b, n, "never-finish") for n in names]
        until(lambda: [coding(t).get("status") for t in tids].count("running") == 2)
        return tids

    first, second, third = held("Held one", "Held two", "Held three")
    going(first), going(second)
    walker("SaveAiLimits", {**limits, "daily_tokens": 1000})
    walker("CancelRun", {"run_id": coding(first).get("id", "")})
    late = ended(third)
    check("tokens: a run that waited while the day's tokens ran out is skipped", late.get("status") == "skipped"
          and "token budget" in late.get("error", "") and late.get("attempts") == 0, late)
    check("  and the one that runs goes on", coding(second).get("status") == "running", coding(second))
    ended(first)
    walker("SaveAiLimits", limits)

    fourth, fifth = (land(b, n, "never-finish") for n in ("Held four", "Held five"))
    until(lambda: coding(fourth).get("status") == "running")
    run = coding(second)
    walker("RemoveProviderKey", {"provider": "anthropic"})
    check("key: removing the key stops the agents", started() is False and key_row().get("connected") is False, key_row())
    ends = [ended(t) for t in (second, fourth, fifth)]
    check("  the runs that were working are cancelled, the one that waited is skipped",
          [r.get("status") for r in ends] == ["cancelled", "cancelled", "skipped"]
          and "stopped" in ends[2].get("error", "") and gone(run), ends)
    again = walker("RetryRun", {"run_id": ends[2].get("id", "")})
    check("  and none can be retried until they are started", again.get("error") == "stopped", again)
    said = walker("StartAgents")
    check("  which takes a key", said.get("error") == "no_key" and started() is False, said)

    walker("StartAgents", {"api_key": BAD_KEY})
    check("refused: a key is not marked before it is tried", key_row().get("refused_at") == "", key_row())
    t = land(b, "Turned away", "plan-and-read")
    run = ended(t)
    check("refused: a key Anthropic refuses fails its run once and is marked", run.get("status") == "failed"
          and "could not sign in" in run.get("error", "") and run.get("attempts") == 1
          and bool(key_row().get("refused_at")), (run, key_row()))
    t = land(b, "After it", "plan-and-read")
    check("  so the next landing queues nothing, and says why", ag.runs(t) == []
          and logged(t, "AI coding run skipped: Anthropic refused the key"), ag.task_log(t))
    asked = walker("StartChat", {"text": "Hello", "project_id": b.pid})
    check("  and a chat is refused for the same reason", asked.get("error") == "key_refused", asked)
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": BAD_KEY})
    chat = (walker("StartChat", {"text": "Hello", "project_id": b.pid}).get("chat") or {}).get("id", "")
    until(lambda: key_row().get("refused_at"))
    check("refused: a chat finds it out too", bool(chat) and bool(key_row().get("refused_at")), chat_of(chat))
    walker("SaveProviderKey", {"provider": "anthropic", "api_key": KEY})
    t = land(b, "On a new key", "plan-and-read")
    run = ended(t)
    check("refused: a new key clears it, and the agents go on", key_row().get("refused_at") == "" and started() is True
          and run.get("status") == "done", (key_row(), run))

    wg.TOKEN = a.session
    check("isolation: the other workspace's key and agents were never touched", started() is True
          and key_row().get("refused_at") == "" and key_row().get("key_last") == KEY[-4:], key_row())


FLOW = "\n".join(["scenario: flow", "- on Ready: valid", "- on Building: needs_design-then-edit",
                  "- on Design: designed", "- on In review: changes-then-approve",
                  "- on Final check: edit-then-clean", "- on Done: summary"])


def on_ready(w, title, notes):
    """A task with an issue, moved onto Ready, which needs a due date; its notes say what each step's fake agent
    does."""
    made = walker("CreateTask", {"title": title, "project_id": w.pid, "step_id": w.back, "notes": notes,
                                 "due_date": "2027-01-29"})
    walker("CreateIssueFromTask", {"task_id": made["id"], "repo_id": w.repo})
    ag.move(made["id"], ag.flow_steps()["Ready"]["id"])
    return made["id"]


def seen_by(run):
    """What the flow scenario said it was told, from the run's summary."""
    with suppress(ValueError):
        return json.loads((run.get("summary") or "{}").split("\n\n")[0])
    return {}


def oldest_first(task_id):
    return list(reversed([r for r in ag.runs(task_id) if r.get("kind") == "implement"]))


def issue_of(task_id):
    return walker("GetTask", {"task_id": task_id}).get("gh_issue_number", 0)


def gap(since, until_):
    """Seconds between two of a run's stamps, as the gate prints them."""
    def at(stamp):
        return datetime.fromisoformat(stamp.replace("Z", "+00:00")).timestamp()
    return f"{at(until_) - at(since):.1f} s"


def wrote_github(task_id):
    """Whether the outbox has logged what it wrote to GitHub for the task: its line starts with "GitHub · "."""
    return any(line.startswith("GitHub · ") for line in ag.task_log(task_id))


def comments_on(number):
    """What the stub was told to post on one issue or pull request of the repository, oldest first."""
    return [c for c in wg.stub_state().get("comments", []) if c["repo"] == REPO and c["number"] == number]


def on_stub(number):
    """An issue as the stub holds it, and its labels."""
    state = wg.stub_state()
    return ((state.get("repos", {}).get(REPO) or {}).get(str(number)) or {},
            state.get("labels", {}).get(f"{REPO}#{number}", []))


def verdict_body(step, owner, verdict, went, extra=""):
    """A verdict's comment as Flowline writes it."""
    return (f"### {owner} on {step}: `{verdict}`\n\n{step} says **{verdict}**.{extra}\n\n"
            f"<sub>Flowline · {went}</sub>")


def reviews_on(number):
    """The reviews the stub was told to post on one pull request of the repository, oldest first."""
    return [r for r in wg.stub_state().get("reviews", []) if r["repo"] == REPO and r["number"] == number]


def merges_of(number):
    return [m for m in wg.stub_state().get("merges", []) if m["repo"] == REPO and m["number"] == number]


def pull_on_stub(number):
    return (wg.stub_state().get("pulls", {}).get(f"{REPO}#{number}") or {}).get("pull", {})


def patches_of(number):
    """How often Flowline set an issue's state."""
    return sum(1 for (method, path, _) in wg.stub_state().get("calls", [])
               if method == "PATCH" and path == f"/repos/{REPO}/issues/{number}")


def check_reads(sha):
    """How often Flowline read a commit's check runs."""
    return sum(1 for (method, path, _) in wg.stub_state().get("calls", [])
               if method == "GET" and path == f"/repos/{REPO}/commits/{sha}/check-runs")


def pull_rules(title, **rules):
    """What the checks and the merge of the pull request opened for a task of that title will answer."""
    ag.stub("/_stub/pull_rules", {"repo": REPO, "title": title, **rules})


def flow_suite():
    """A project that runs on its own (#276): each run ends with a verdict through finish_step that moves the
    task, nobody is asked, a change is pushed with no hold, Final check's one cleanup is a second pull request,
    and what each verdict says goes to the task's issue with its labels, which closes at Done. A workspace of its own, last, since it takes the installation and its
    runs would count against another's day."""
    c = workspace("acp-c")
    check("on its own: connect GitHub", wg.connect(INST).get("ok"))
    walker("AddRepo", {"full_name": REPO, "project_id": c.pid})
    c.repo = wg.repo_id(REPO)
    walker("SetRepoLabelSync", {"repo_id": c.repo, "enabled": True})
    line = ag.flow_steps()
    ready, review, done = line["Ready"]["id"], line["In review"]["id"], line["Done"]["id"]
    token = f"stub-install-token-{INST}"

    off = on_ready(c, "Not on its own", FLOW)
    run = ended(off)
    seen = seen_by(run)
    check("on its own: off, a run is told nothing of verdicts, and the verdict it gives moves nothing",
          seen.get("finish") is False and seen.get("kept") is True and run.get("verdict") == "valid"
          and "does not run on its own" in json.dumps(seen.get("reply"))
          and walker("GetTask", {"task_id": off}).get("step_id") == ready
          and logged(off, "valid · Kept: the project does not run on its own"), (seen, ag.task_log(off)))
    ag.move(off, line["Final check"]["id"])
    until(lambda: len(oldest_first(off)) == 2 and oldest_first(off)[-1].get("status") in ag.SETTLED, 90)
    run = oldest_first(off)[-1]
    seen = seen_by(run)
    check("  and off, Final check reads only, though an arrow from it takes a pull request now",
          seen.get("step") == "Final check" and run.get("may_edit") is False and run.get("pushed") is False
          and seen.get("todo") == "clean" and run.get("verdict") == "clean"
          and walker("GetTask", {"task_id": off}).get("step_id") == line["Final check"]["id"], (seen, run))
    got = walker("SetOnItsOwn", {"project_id": c.pid, "on_its_own": True})
    mine = next((p for p in (ag.reports("ListProjects") or [[]])[0] if p.get("id", p.get("__jid")) == c.pid), {})
    check("on its own: the switch turns on and the project keeps it", got.get("on_its_own") is True
          and mine.get("on_its_own") is True, (got, mine))

    held = on_ready(c, "Not valid", "scenario: flow\n- on Ready: hold")
    run = ended(held)
    check("on its own: hold keeps the task on Ready for a person, and says so", run.get("verdict") == "hold"
          and walker("GetTask", {"task_id": held}).get("step_id") == ready
          and logged(held, "hold · Held on Ready for a person"), (run, ag.task_log(held)))
    number = issue_of(held)
    until(lambda: wrote_github(held), 60)
    posted = comments_on(number)
    check("  and its comment goes on the task's issue as the App, headed by the step's owner and the step",
          [p["body"] for p in posted] == [verdict_body("Ready", "Product Engineer", "hold", "Held on Ready for a person")]
          and all(p["token"] == token for p in posted)
          and logged(held, f"GitHub · commented on {REPO} #{number}"), (posted, ag.task_log(held)))
    check("  and a run on a project that does not run on its own writes nothing there", comments_on(issue_of(off)) == [],
          comments_on(issue_of(off)))
    ag.move(held, done)
    issue, _ = on_stub(number)
    check("  moved onto Done by a person, its issue closes though the repository does not close issues",
          issue.get("state") == "closed" and wg.repo_flag(REPO, "auto_close") is False
          and logged(held, f"Moved to Done · Model Oversight Engineer · closed {REPO} #{number}"),
          (issue.get("state"), ag.task_log(held)))

    odd = on_ready(c, "A verdict no step offers", "scenario: flow\n- on Ready: shipped")
    run = ended(odd)
    seen = seen_by(run)
    check("on its own: a verdict the step does not offer is refused with the ones it does, and moves nothing",
          seen.get("kept") is False and seen.get("reply") == "This step's verdicts are valid, hold."
          and run.get("verdict") == "" and walker("GetTask", {"task_id": odd}).get("step_id") == ready, seen)
    shut = issue_of(odd)
    ag.stub("/_stub/close", {"repo": REPO, "number": shut})
    ag.move(odd, done)
    check("  moved onto Done once its issue was closed on GitHub, it is not closed again, and the line says so",
          patches_of(shut) == 0 and walker("GetTask", {"task_id": odd}).get("gh_issue_state") == "closed"
          and logged(odd, f"Moved to Done · Model Oversight Engineer · {REPO} #{shut} was already closed"),
          (patches_of(shut), ag.task_log(odd)))
    secret = on_ready(c, "Says the key", "scenario: flow\n- on Ready: hold\nsay: " + KEY)
    run = ended(secret)
    until(lambda: wrote_github(secret), 60)
    posted = comments_on(issue_of(secret))
    check("on its own: a saved key in a comment is hidden in the card and on GitHub", comments_on(issue_of(odd)) == []
          and run.get("verdict_note") == "Ready says **hold**. [hidden]" and len(posted) == 1
          and KEY not in posted[0]["body"] and "[hidden]" in posted[0]["body"], (run.get("verdict_note"), posted))

    pull_rules("Flow on its own", checks=[{"name": "test", "conclusion": "success"}], pending_reads=2)
    tid = on_ready(c, "Flow on its own", FLOW)
    until(lambda: len(oldest_first(tid)) == 11 and oldest_first(tid)[-1].get("status") in ag.SETTLED
          and logged(tid, "summary · The task is done"), 600)
    # Final check's GitHub line can come in the tick that logs the summary, so wait for the comment itself.
    until(lambda: any("on Done: `summary`" in c["body"] for c in comments_on(issue_of(tid))), 120)
    rows = oldest_first(tid)
    seen = [seen_by(r) for r in rows]
    task = walker("GetTask", {"task_id": tid})
    number, pr, cleanup = task["gh_issue_number"], rows[3].get("pr_number"), rows[7].get("pr_number")
    with suppress(KeyError, ValueError, IndexError):
        print("     measured: Ready to Done's summary " + gap(rows[0]["queued_at"], rows[10]["finished_at"])
              + ", the first approve to Final check " + gap(rows[6]["finished_at"], rows[7]["queued_at"])
              + ", the cleanup's push to In review " + gap(rows[7]["finished_at"], rows[8]["queued_at"])
              + ", its approve to Final check " + gap(rows[8]["finished_at"], rows[9]["queued_at"]))
    check("on its own: Ready to Done by verdicts alone, through Design, a review's changes and a cleanup",
          [s.get("step") for s in seen] == ["Ready", "Building", "Design", "Building", "In review", "Building",
                                            "In review", "Final check", "In review", "Final check", "Done"]
          and [r.get("verdict") for r in rows] == ["valid", "needs_design", "designed", "", "changes", "",
                                                   "approve", "", "approve", "clean", "summary"]
          and all(r.get("status") == "done" for r in rows), [(s.get("step"), r.get("verdict"), r.get("status"),
                                                              r.get("error")) for s, r in zip(seen, rows)])
    check("  each told how to finish, with its own step's verdicts",
          all(s.get("finish") for s in seen) and seen[0].get("verdicts") == ["valid", "hold"]
          and seen[1].get("verdicts") == ["needs_design", "hold"] and seen[4].get("verdicts")
          == ["changes", "approve", "hold"] and seen[7].get("verdicts") == ["clean", "hold"]
          and seen[9].get("verdicts") == ["clean", "hold"] and seen[10].get("verdicts") == ["summary", "hold"],
          [s.get("verdicts") for s in seen])
    check("  and what the step before said when its verdict brought the task here, the review's points included",
          [s.get("before") for s in seen] == ["", "Ready", "Building", "Design", "", "In review", "",
                                              "In review", "", "In review", "Final check"]
          and seen[5].get("before_note") == "In review says **changes**."
          and seen[10].get("before_note") == "Final check says **clean**.", [s.get("before") for s in seen])
    pulls = made_pulls(rows[3].get("branch"))
    check("  both changes pushed with nobody asked, onto one pull request", rows[3].get("pushed") is True
          and rows[5].get("pushed") is True and rows[5].get("follow_up") == 1 and len(pulls) == 1
          and commits_on(rows[3].get("branch", ""), past_first=True) == 2 and pr == pulls[0].get("number")
          and all(r.get("waited") == 0 for r in rows)
          and [o for r in rows for (_, _, o) in told_agent(r)] == ["allow-once", "allow-once", "allow-once"],
          (rows[3], rows[5], pulls, [told_agent(r) for r in rows]))
    check("  each move in one log line, and an approval merges the pull request once its checks pass",
          logged(tid, "Moved to Building · AI coding run · nothing changed · valid")
          and logged(tid, "Moved to Design · AI coding run · nothing changed · needs_design")
          and logged(tid, "Moved to Building · AI coding run · nothing changed · changes")
          and logged(tid, f"approve · Merges PR {REPO} #{pr} once its checks pass"), ag.task_log(tid))
    check("  and a run's comment is in its card", rows[4].get("verdict_note") == "In review says **changes**.",
          rows[4])

    head = rows[5].get("head_sha")
    merged = merges_of(pr)
    check("  the merge waits for the checks, then merges the commit the review read, as the App",
          check_reads(head) >= 3 and [(m["method"], m["sha"], m["token"]) for m in merged] == [("merge", head, token)]
          and pull_on_stub(pr).get("merged") is True, (check_reads(head), merged))
    reviews = reviews_on(pr)
    check("  In review's two verdicts are reviews on the pull request, each on the commit it read",
          [(r["event"], r["commit_id"], r["body"]) for r in reviews] == [
              ("COMMENT", rows[3].get("head_sha"), verdict_body("In review", "Product Engineer", "changes", "Moved to Building")),
              ("COMMENT", head, verdict_body("In review", "Product Engineer", "approve",
                                             f"Merges PR {REPO} #{pr} once its checks pass"))]
          and rows[3].get("head_sha") != head, reviews)

    fixes = made_pulls(rows[7].get("branch"))
    check("  Final check's first run makes the one cleanup, in a checkout that holds the merge, as a second "
          "pull request that names the first",
          rows[7].get("may_edit") is True and seen[7].get("cleanup") is True and seen[7].get("edited") == 2
          and rows[7].get("pushed") is True and rows[7].get("follow_up") == 0 and len(fixes) == 1
          and cleanup == fixes[0].get("number") and cleanup != pr and task.get("pr_number") == cleanup
          and f"made this cleanup pull request, after #{pr}, for the task" in fixes[0].get("body", "")
          and logged(tid, f"Moved to In review · AI coding run · 1 file changed · opened PR {REPO} #{cleanup}"),
          (rows[7], seen[7], fixes, ag.task_log(tid)))
    bodies = [pull_on_stub(n).get("body", "") for n in (pr, cleanup)]
    check("  each edit run is told not to name finish_step, and a paragraph that does stays out of its pull request",
          seen[3].get("quiet") is True and seen[7].get("quiet") is True and seen[0].get("quiet") is False
          and all('"todo": "edit"' in b and "finish_step" not in b for b in bodies)
          and "finish_step" in rows[7].get("summary", ""), bodies)
    fixed = rows[7].get("head_sha")
    check("  which is reviewed on the commit it pushed and merged once its checks pass, back to Final check",
          [(r["event"], r["commit_id"], r["body"]) for r in reviews_on(cleanup)] == [
              ("COMMENT", fixed, verdict_body("In review", "Product Engineer", "approve",
                                              f"Merges PR {REPO} #{cleanup} once its checks pass"))]
          and [(m["method"], m["sha"], m["token"]) for m in merges_of(cleanup)] == [("merge", fixed, token)]
          and seen[8].get("edited") == 3
          and sum("Moved to Final check · PR merged by Flowline" in line for line in ag.task_log(tid)) == 2,
          (reviews_on(cleanup), merges_of(cleanup), ag.task_log(tid)))
    check("  then Final check reads only, and its clean takes the task to Done, and the poll moves nothing twice",
          rows[9].get("may_edit") is False and seen[9].get("cleanup") is False and rows[9].get("pushed") is False
          and seen[9].get("edited") == 3 and task.get("step_id") == done and task.get("pr_state") == "merged"
          and logged(tid, "Moved to Done · AI coding run · nothing changed · clean")
          and not logged(tid, "Moved to Final check · PR merged ·"), (rows[9], seen[9], ag.task_log(tid)))
    posted = comments_on(number)
    check("  every other verdict's comment is on the issue, in order, each saying where the task went, Done's "
          "summary last",
          [p["body"] for p in posted] == [
              verdict_body("Ready", "Product Engineer", "valid", "Moved to Building"),
              verdict_body("Building", "Model Pilot Engineer", "needs_design", "Moved to Design"),
              verdict_body("Design", "Architect", "designed", "Moved to Building"),
              verdict_body("Final check", "Model Oversight Engineer", "clean", "Moved to Done"),
              verdict_body("Done", "Model Oversight Engineer", "summary", "The task is done")]
          and all(p["token"] == token for p in posted) and comments_on(pr) == [] and comments_on(cleanup) == []
          and logged(tid, "summary · The task is done")
          and logged(tid, f"GitHub · commented on {REPO} #{number}"), [p["body"].split("\n")[0] for p in posted])
    issue, labels = on_stub(number)
    check("  the labels follow the moves, on the issue and on the pull request",
          labels == ["validated"] and on_stub(pr)[1] == []
          and logged(tid, f"GitHub · commented on {REPO} #{number} · labelled needs-design")
          and logged(tid, f"GitHub · commented on {REPO} #{number} · removed needs-design")
          and logged(tid, f"GitHub · reviewed {REPO} #{pr} · removed ready-to-review · labelled changes-requested")
          and logged(tid, "GitHub · removed changes-requested · labelled ready-to-review")
          and logged(tid, f"GitHub · reviewed {REPO} #{pr} · merged {REPO} #{pr} · removed ready-to-review"),
          (labels, on_stub(pr)[1], on_stub(cleanup)[1], ag.task_log(tid)))
    check("  and the merge closed the issue, as GitHub does, so Done does not close it again",
          issue.get("state") == "closed" and task.get("gh_issue_state") == "closed" and patches_of(number) == 0
          and not logged(tid, f"closed {REPO} #{number}")
          and logged(tid, f"GitHub · commented on {REPO} #{number}"), (issue, ag.task_log(tid)))
    stops_suite(c)


STRAIGHT = "\n".join(["scenario: flow", "- on Ready: valid", "- on Building: edit", "- on In review: approve"])


def stops_suite(c):
    """What keeps an approved pull request from merging, and the rounds a review may send back, each kept on In
    review with its reason; the four run side by side."""
    review = ag.flow_steps()["In review"]["id"]
    pull_rules("Checks fail", checks=[{"name": "test", "conclusion": "success"}, {"name": "lint", "conclusion": "failure"}])
    pull_rules("Checks slow", checks=[{"name": "build"}], pending_reads=10000)
    pull_rules("Merge refused", unreadable=True, mergeable_state="blocked",
               refuse={"status": 405, "message": "At least 1 approving review is required by reviewers with write access."})
    tasks = {title: on_ready(c, title, notes) for title, notes in [
        ("Checks fail", STRAIGHT), ("Checks slow", STRAIGHT), ("Merge refused", STRAIGHT),
        ("Review rounds", STRAIGHT.replace("- on In review: approve", "- on In review: changes"))]}

    def stopped(title, words):
        return until(lambda: any(line.startswith("GitHub · reviewed ") and words in line
                                 for line in ag.task_log(tasks[title])), 300)

    def kept(title):
        t = walker("GetTask", {"task_id": tasks[title]})
        return t, t.get("step_id") == review and merges_of(t.get("pr_number")) == [] and t.get("pr_state") == "open"

    stopped("Checks fail", "not merged: the check lint failed")
    t, ok = kept("Checks fail")
    check("stops: a failing check keeps the task on In review, with the check's name", ok
          and logged(tasks["Checks fail"], f"GitHub · reviewed {REPO} #{t['pr_number']} · not merged: the check lint failed"),
          (t, ag.task_log(tasks["Checks fail"])))
    stopped("Merge refused", "not merged: At least")
    t, ok = kept("Merge refused")
    check("stops: a merge GitHub refuses keeps it there, in GitHub's words, when the checks cannot be read", ok
          and logged(tasks["Merge refused"], f"GitHub · reviewed {REPO} #{t['pr_number']} · not merged: At least 1 "
                     "approving review is required by reviewers with write access."), (t, ag.task_log(tasks["Merge refused"])))
    stopped("Checks slow", "not merged: the check build did not finish")
    t, ok = kept("Checks slow")
    check("stops: a check that does not finish in time keeps it there too", ok
          and logged(tasks["Checks slow"], f"GitHub · reviewed {REPO} #{t['pr_number']} · not merged: the check build "
                     f"did not finish in {CHECKS} seconds"), (t, ag.task_log(tasks["Checks slow"])))
    rounds = tasks["Review rounds"]
    until(lambda: logged(rounds, "follow-ups, so a person decides")
          and sum(line.startswith("GitHub · reviewed ") for line in ag.task_log(rounds)) == 4, 420)
    t, ok = kept("Review rounds")
    builds = [r for r in oldest_first(rounds) if seen_by(r).get("step") == "Building"]
    check("stops: after three follow-ups the review's verdict keeps it on In review, with the last review posted", ok
          and [r.get("follow_up") for r in builds] == [0, 1, 2, 3]
          and logged(rounds, f"changes · Stayed on In review · PR #{t['pr_number']} has had 3 follow-ups, so a person decides")
          and [r["event"] for r in reviews_on(t["pr_number"])] == ["COMMENT"] * 4,
          ([(r.get("follow_up"), r.get("status")) for r in builds], reviews_on(t["pr_number"]), ag.task_log(rounds)))


def main() -> int:
    if not check("server ready within timeout", wg.wait_ready()):
        return 2
    bridge = os.environ.get("FLOWLINE_BRIDGE", "")
    if not check("FLOWLINE_BRIDGE names a built bridge and FLOWLINE_GATE_RESTART starts the server",
                 os.access(bridge, os.X_OK) and bool(os.environ.get("FLOWLINE_GATE_RESTART")), bridge):
        return 2
    try:
        if check("the server starts again with a sandbox host", serve(**with_host())):
            a, b = setup_suite()
            main_suite(a, b)
            agent_suite(a)
            ask_suite(a, b)
            push_suite(a)
            skip_suite(b)
            commit_suite(a)
            codex_suite(a, b)
            chat_suite(a, b)
            repo_suite(a, b)
            key_suite(a, b)
            restart_suite(a, slots_suite(a, b))
            limits_suite(a, b)
            flow_suite()
    finally:
        kill_bridges(RIG)
        back = serve()
        shutil.rmtree(RIG, ignore_errors=True)
    check("the server is back with no sandbox host", back and walker("ListAiKeys").get("sandbox_ready") is False)
    print("acp gate: " + ("PASS" if not wg.FAILS else f"FAIL ({len(wg.FAILS)})"))
    return 1 if wg.FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
