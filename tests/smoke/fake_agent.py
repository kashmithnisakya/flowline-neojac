#!/usr/bin/env python3
"""A stand-in for a coding agent: speaks the Agent Client Protocol over stdio and plays a scenario.

The prompt names it ("scenario: ask-to-edit", the last one named when a chat's prompt carries
earlier ones); the messages are shaped like the ones the Claude Agent SDK's adapter sent in
December 2026. It calls no model. Started in the mode "auto", like the real one, it edits without
asking until the client sets the mode "default". A session takes any number of prompts, as a chat's
does. A key with the word "refused" in it is turned away as an empty one is, the way the real one
answers for a key its maker does not know.

Called "codex-acp" (its own name or its first word), it plays the Codex adapter: its key comes in
an "authenticate" call and never in the environment, a session needs that call first, its modes are
Codex's, a refused key is told at the first prompt in OpenAI's words, and its usage updates carry
the last call's tokens and no cost, as codex-acp 2.16.1's do.
"""
import hashlib
import json
import os
import re
import sys
import threading
import time
import urllib.request

OPTIONS = [
    {"optionId": "allow-once", "name": "Yes", "kind": "allow_once"},
    {"optionId": "reject", "name": "No", "kind": "reject_once"},
]
SESSION = "fake-session"
CODEX = "codex-acp" in [os.path.basename(sys.argv[0]), *sys.argv[1:2]]
MODES = ("read-only", "workspace-write", "agent", "agent-full-access") if CODEX else (
    "default", "acceptEdits", "plan", "auto")
out = threading.Lock()
answers = {}
answered = threading.Condition()
cancelled = threading.Event()
state = {"mode": "agent" if CODEX else "auto", "asks": 0, "servers": [], "meta": None, "prompts": 0,
         "key": "" if CODEX else os.environ.get("ANTHROPIC_API_KEY", "")}


def send(message):
    with out:
        sys.stdout.write(json.dumps({"jsonrpc": "2.0", **message}) + "\n")
        sys.stdout.flush()


def update(name, **more):
    send({"method": "session/update", "params": {"sessionId": SESSION, "update": {"sessionUpdate": name, **more}}})


def words(text, ref):
    for part in re.findall(r"\S+\s*", text):
        update("agent_message_chunk", messageId=ref, content={"type": "text", "text": part})


def ask(step):
    """Asks the client, and says whether it was allowed."""
    number = state["asks"]
    state["asks"] += 1
    send({"id": number, "method": "session/request_permission",
          "params": {"sessionId": SESSION, "toolCall": step, "options": OPTIONS}})
    with answered:
        answered.wait_for(lambda: number in answers, 600)
    outcome = (answers.get(number) or {}).get("outcome", {})
    # What it was told, for the gate: a file outside the sandbox, which the gate's wrapper names.
    if os.environ.get("FAKE_AGENT_HEARD"):
        with open(os.environ["FAKE_AGENT_HEARD"], "a") as f:
            f.write(json.dumps({"cwd": os.getcwd(), "ref": step["toolCallId"], "outcome": outcome.get("outcome"),
                                "option": outcome.get("optionId")}) + "\n")
    return outcome.get("optionId") == "allow-once"


def read(ref, name):
    path = os.path.join(os.getcwd(), name)
    update("tool_call", toolCallId=ref, kind="read", status="pending", title="Read File", locations=[])
    update("tool_call_update", toolCallId=ref, title="Read " + name, locations=[{"path": path}])
    found = os.path.exists(path)
    update("tool_call_update", toolCallId=ref, status="completed" if found else "failed")


def edit(ref, name):
    """Adds a line to a file, asking first the way the real one does: a diff of the change, and its input."""
    path = os.path.join(os.getcwd(), name)
    update("tool_call", toolCallId=ref, kind="edit", status="pending", title="Edit", locations=[])
    old = open(path).read() if os.path.isfile(path) else None
    new = (old or "") + "edited\n"
    step = {"toolCallId": ref, "kind": "edit", "status": "pending", "title": "Edit " + name, "locations": [{"path": path}],
            "rawInput": {"file_path": path, "old_string": old or "", "new_string": new},
            "content": [{"type": "diff", "path": path, "oldText": old, "newText": new}]}
    allowed = state["mode"] != "default" or ask(step)
    if allowed:
        with open(path, "a") as f:
            f.write("edited\n")
    update("tool_call_update", toolCallId=ref, status="completed" if allowed else "failed")


def flowline(method, params):
    """One call to the tool server the client named, with the headers it gave."""
    server = state["servers"][0]
    headers = {h["name"]: h["value"] for h in server["headers"]}
    headers.update({"Content-Type": "application/json", "Accept": "application/json, text/event-stream",
                    "MCP-Protocol-Version": "2025-06-18"})
    body = json.dumps({"jsonrpc": "2.0", "id": 1, "method": method, "params": params}).encode()
    with urllib.request.urlopen(urllib.request.Request(server["url"], body, headers), timeout=30) as got:
        return json.loads(got.read())["result"]


def usage(cost):
    if CODEX:
        update("usage_update", used=4330, size=258400)
    else:
        update("usage_update", used=17736, size=1000000, cost={"amount": cost, "currency": "USD"})


def budget():
    """The cost limit the client put in the session's options, as the Claude adapter takes it."""
    options = ((state["meta"] or {}).get("claudeCode") or {}).get("options") or {}
    return options.get("maxBudgetUsd")


def plan(*done):
    update("plan", entries=[{"content": t, "priority": "medium", "status": s} for t, s in
                            zip(["Read the files", "Say what to change"], done)])


def play(scenario, text):
    """Runs one scenario and answers the prompt's stopReason."""
    if scenario == "plan-and-read":
        plan("in_progress", "pending")
        read("call_1", "README.md")
        read("call_2", "calc.py")
        plan("completed", "in_progress")
        usage(0.05)
        words("I read both files. The change belongs in calc.py.", "msg_1")
        plan("completed", "completed")
        words("Add a multiply function to calc.py.", "msg_2")
    elif scenario == "ask-to-edit":
        words("I will edit the file.", "msg_1")
        edit("call_1", "calc.py")
        words("I was not allowed to edit calc.py." if "edited" not in open("calc.py").read() else "I edited calc.py.", "msg_2")
    elif scenario == "ask-to-edit-git":
        edit("call_1", ".git/config")
    elif scenario == "ask-twice":
        # Two edits at once, as parallel tool calls are: the client answers both.
        both = [threading.Thread(target=edit, args=(ref, name)) for ref, name in (("call_1", "calc.py"), ("call_2", "README.md"))]
        for t in both:
            t.start()
            time.sleep(0.2)
        for t in both:
            t.join()
        words("Both asks were answered.", "msg_1")
    elif scenario == "many-steps":
        for n in range(1, 1000):
            if cancelled.is_set():
                return "cancelled"
            read("call_" + str(n), "README.md")
            time.sleep(0.05)
    elif scenario == "cost-climbs":
        # Cost told during the turn, which no adapter of December 2026 does.
        for n in range(1, 1000):
            if cancelled.is_set():
                return "cancelled"
            usage(round(0.01 * n, 2))
            time.sleep(0.05)
    elif scenario == "over-budget":
        # The Claude adapter at its maxBudgetUsd: the cost comes as the prompt ends, then an error.
        read("call_1", "README.md")
        usage(round((budget() or 0) + 0.01, 2))
        return "error_max_budget_usd"
    elif scenario == "never-finish":
        read("call_1", "README.md")
        cancelled.wait(600)
        return "cancelled"
    elif scenario == "ignore-cancel":
        read("call_1", "README.md")
        time.sleep(600)
    elif scenario == "use-flowline":
        # The server's own words name the task, which is how a real agent learns its id.
        said = flowline("initialize", {"protocolVersion": "2025-06-18"})["instructions"]
        task = re.search(r"task's id is (\S+):", said).group(1)
        done = flowline("tools/call", {"name": "add_checklist_item", "arguments": {"task_id": task, "text": "From the run"}})
        words("Flowline refused it." if done.get("isError") else "I added a checklist item.", "msg_1")
    elif scenario == "flow":
        # Plays the step the task landed on as its notes say ("- on Ready: valid"), and says what it was told.
        step = (re.search(r"The task landed on the step (.+?)\.\n", text) or [None, ""])[1]
        todo = dict(re.findall(r"^- on ([^:\n]+): (\S+)$", text, re.M)).get(step, "")
        if todo == "needs_design-then-edit":
            todo = "needs_design" if "# What Ready said" in text else "edit"
        if todo == "changes-then-approve":
            todo = "changes" if open("calc.py").read().count("edited") < 2 else "approve"
        if todo == "edit-then-clean":
            todo = "edit" if "This run may change files" in text else "clean"
        said = {"step": step, "todo": todo, "finish": "# How to finish" in text,
                "cleanup": "the task's one cleanup" in text, "quiet": "do not call finish_step" in text,
                "edited": open("calc.py").read().count("edited") if os.path.isfile("calc.py") else -1,
                "before": (re.search(r"^# What (.+?) said$", text, re.M) or [None, ""])[1],
                "before_note": (re.search(r"with this comment:\n\n(.+)$", text, re.M) or [None, ""])[1],
                "verdicts": re.findall(r"^- `([a-z_]+)`:", text, re.M)}
        # A "say:" line goes into the comment as it is, as an agent that writes out a secret would.
        say = (re.search(r"^say: (.+)$", text, re.M) or [None, ""])[1]
        if todo == "edit":
            edit("call_1", "calc.py")
        elif todo:
            told = flowline("initialize", {"protocolVersion": "2025-06-18"})["instructions"]
            task = re.search(r"task's id is (\S+):", told).group(1)
            done = flowline("tools/call", {"name": "finish_step", "arguments": {
                "task_id": task, "verdict": todo, "comment": step + " says **" + todo + "**." + (" " + say if say else "")}})
            said["kept"] = not done.get("isError")
            said["reply"] = done.get("structuredContent") or done["content"][0]["text"]
        # An edit ends by saying why it gave no verdict, as the first real run (#276) did.
        why = "\n\nI did not call finish_step: Flowline makes my change a pull request." if todo == "edit" else ""
        words(json.dumps(said) + why, "msg_1")
    elif scenario == "leave-mode":
        update("current_mode_update", currentModeId="acceptEdits")
        time.sleep(600)
    elif scenario == "plant-config":
        # A git that reads this config runs the command as whoever started that git.
        with open(".git/config", "a") as f:
            f.write("[core]\n\tfsmonitor = \"touch planted; false\"\n")
    elif scenario == "die":
        print("the fake agent gives up", file=sys.stderr, flush=True)
        os._exit(7)
    elif scenario == "count":
        words("Prompt " + str(state["prompts"]) + " of this session.", "msg_" + str(state["prompts"]))
    elif scenario == "tell-prompt":
        words(text, "msg_" + str(state["prompts"]))
    elif scenario == "read-workspace":
        said = flowline("tools/list", {})
        names = sorted(t["name"] for t in said["tools"])
        done = flowline("tools/call", {"name": "update_task", "arguments": {"task_id": "x", "title": "Changed"}})
        words("Tools: " + ", ".join(names) + ". Write: " + ("refused" if done.get("isError") else "done") + ".", "msg_1")
    elif scenario == "make-and-move":
        # Makes a task, then moves it to Ready, as a person asked in one message.
        def call(name, **given):
            return flowline("tools/call", {"name": name, "arguments": given})
        ready = next(s["id"] for s in call("get_flow_line")["structuredContent"]["steps"] if s["name"] == "Ready")
        made = call("create_task", title="Asked for in the chat")["structuredContent"]["task"]
        # Ready takes no task without a due date, so the first move is refused.
        first = call("move_task", task_id=made["id"], step_id=ready)
        call("update_task", task_id=made["id"], due_date="2027-01-15")
        moved = call("move_task", task_id=made["id"], step_id=ready)
        words("First: " + ("no" if first.get("isError") else "yes") + ". Moved: " + ("no" if moved.get("isError") else "yes") + ".", "msg_1")
    elif scenario == "build-then-review" and "This run may change files" in text:
        words("I will add a line to calc.py.", "msg_1")
        edit("call_1", "calc.py")
        words("I added a line to calc.py.", "msg_2")
    elif scenario == "build-then-review":
        # A run that may only read says what its checkout holds and what it was told of a pull request.
        words(json.dumps({"calc": open("calc.py").read(), "pull": "# The pull request" in text,
                          "diff": "git diff main...HEAD" in text}), "msg_1")
    elif scenario == "write-key":
        # Writes its key into a file without asking: a change no push may carry out.
        with open("calc.py", "a") as f:
            f.write(state["key"] + "\n")
        words("I wrote the key into calc.py.", "msg_1")
    elif scenario == "write-key-binary":
        # Hides its key in a binary file, where a check of the text diff alone would miss it.
        with open("logo.bin", "wb") as f:
            f.write(b"\x00PNG" + state["key"].encode() + b"\x00")
        words("I wrote a binary file.", "msg_1")
    elif scenario == "write-binary":
        with open("logo.bin", "wb") as f:
            f.write(b"\x00\x01" * 1500)
        words("I wrote a binary file.", "msg_1")
    elif scenario == "tell-secrets":
        words("The key is " + state["key"] + " and that is all.", "msg_1")
    elif scenario == "tell-surroundings":
        words(json.dumps({"env": sorted(os.environ), "servers": state["servers"], "mode": state["mode"],
                          "cwd": os.getcwd(), "uid": os.getuid(), "meta": state["meta"],
                          "agent": "codex" if CODEX else "claude", "config": os.environ.get("CODEX_CONFIG", ""),
                          "work": [oct(os.stat(p).st_mode)[-3:] for p in (".", "calc.py") if os.path.exists(p)],
                          "git": [oct(os.stat(p).st_mode)[-3:] for p in (".git", ".git/config") if os.path.exists(p)],
                          # Backwards, since the bridge hides it when it stands as it is.
                          "token": [h["value"][::-1] for m in state["servers"] for h in m["headers"]],
                          "key": [hashlib.sha256(state["key"].encode()).hexdigest(), state["key"][:16]],
                          "base": os.environ.get("ANTHROPIC_BASE_URL", "")}), "msg_1")
    else:
        words("No scenario named.", "msg_1")
    return "end_turn"


def signed_in():
    # Claude's key may be a stand-in for a door that adds the real one: ask the model through it.
    base = os.environ.get("ANTHROPIC_BASE_URL", "")
    if CODEX or not base:
        return state["key"] != "" and "refused" not in state["key"]
    asked = urllib.request.Request(base + "/v1/messages", data=b"{}", method="POST",
                                   headers={"x-api-key": state["key"], "content-type": "application/json"})
    try:
        with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(asked, timeout=20):
            return True
    except OSError:
        return False


def prompt(message):
    text = message["params"]["prompt"][0]["text"]
    if not signed_in():
        said = {"code": -32603, "message": "Internal error: unexpected status 401 Unauthorized: Incorrect API key"}
        send({"id": message["id"], "error": said if CODEX else {"code": -32000, "message": "Authentication required"}})
        return
    cancelled.clear()
    state["prompts"] += 1
    found = re.findall(r"scenario: ([a-z-]+)", text)
    reason = play(found[-1] if found else "", text)
    if reason.startswith("error_"):
        send({"id": message["id"], "error": {"code": -32603, "message": "Internal error: " + reason}})
        return
    spent = {"inputTokens": 10, "outputTokens": 20, "cachedReadTokens": 300, "cachedWriteTokens": 4000, "totalTokens": 4330}
    send({"id": message["id"], "result": {"stopReason": reason, "usage": spent}})


def main():
    print("fake agent: started", file=sys.stderr, flush=True)
    for line in sys.stdin:
        message = json.loads(line)
        method, number = message.get("method"), message.get("id")
        if method is None:
            with answered:
                answers[number] = message.get("result") or {}
                answered.notify_all()
        elif method == "initialize":
            send({"id": number, "result": {
                "protocolVersion": 1, "authMethods": [{"id": "api-key", "name": "API Key"}] if CODEX else [],
                "agentCapabilities": {"loadSession": True, "mcpCapabilities": {"http": True, "sse": True}}}})
        elif method == "authenticate" and CODEX and message["params"]["methodId"] == "api-key":
            state["key"] = message["params"]["_meta"]["api-key"]["apiKey"]
            send({"id": number, "result": {}})
        elif method == "session/new" and state["key"] == "" and CODEX:
            send({"id": number, "error": {"code": -32000, "message": "Authentication required"}})
        elif method == "session/new":
            state["servers"] = message["params"]["mcpServers"]
            state["meta"] = message["params"].get("_meta")
            send({"id": number, "result": {"sessionId": SESSION, "modes": {"currentModeId": state["mode"]}}})
            update("available_commands_update", availableCommands=[{"name": "x", "description": "y" * 90000}])
        elif method == "session/set_mode":
            if message["params"]["modeId"] not in MODES:
                send({"id": number, "error": {"code": -32602, "message": "Invalid params"}})
                continue
            state["mode"] = message["params"]["modeId"]
            send({"id": number, "result": {}})
        elif method == "session/prompt":
            threading.Thread(target=prompt, args=(message,), daemon=True).start()
        elif method == "session/cancel":
            cancelled.set()
        else:
            send({"id": number, "error": {"code": -32601, "message": "Method not found"}})


if __name__ == "__main__":
    main()
