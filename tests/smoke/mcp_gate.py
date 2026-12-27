#!/usr/bin/env python3
"""Smoke test for the MCP endpoint (POST /mcp) against a running server: the
access tokens a workspace makes and revokes, the protocol's two shapes (the
stateless 2026-07-28 revision and the older initialize handshake), every
tool against the walkers it wraps, a read-only token, and the isolation
between two workspaces' tokens. Reuses webhook_gate's helpers.
Usage: mcp_gate.py [base_url]"""
import base64
import json
import sys
import urllib.error
import urllib.request

import webhook_gate as wg
from webhook_gate import check, walker

MODERN = "2026-07-28"
LEGACY = "2025-06-18"
STEPS = ["Incoming", "Ready", "Building", "Design", "In review", "Final check", "Done"]
READS = ["get_workspace", "get_flow_line", "get_board", "list_tasks", "get_task"]
WRITES = ["create_task", "update_task", "move_task", "add_checklist_item", "set_checklist_item"]
META = {"io.modelcontextprotocol/protocolVersion": MODERN,
        "io.modelcontextprotocol/clientCapabilities": {},
        "io.modelcontextprotocol/clientInfo": {"name": "mcp-gate", "version": "1"}}


def post(token, body, headers=None, raw=None, method="POST"):
    """One request to /mcp: its status, its headers and its JSON (or {})."""
    h = {"Accept": "application/json, text/event-stream", "Content-Type": "application/json"}
    if token:
        h["Authorization"] = f"Bearer {token}"
    h.update(headers or {})
    data = raw if raw is not None else (json.dumps(body).encode() if body is not None else None)
    r = urllib.request.Request(wg.BASE + "/mcp", data=data, method=method, headers=h)
    try:
        with urllib.request.urlopen(r, timeout=90) as resp:
            status, got, text = resp.status, dict(resp.headers), resp.read()
    except urllib.error.HTTPError as e:
        status, got, text = e.code, dict(e.headers), e.read()
    try:
        said = json.loads(text) if text else {}
    except ValueError:
        said = {}
    return status, got, said if isinstance(said, dict) else {}


def rpc(token, method, params=None, headers=None, meta=True):
    """A request of the 2026-07-28 revision, with the headers it must carry."""
    params = dict(params or {})
    if meta:
        params["_meta"] = META
    h = {"MCP-Protocol-Version": MODERN, "Mcp-Method": method}
    if method == "tools/call":
        h["Mcp-Name"] = str(params.get("name", ""))
    h.update(headers or {})
    h = {k: v for k, v in h.items() if v is not None}
    return post(token, {"jsonrpc": "2.0", "id": 1, "method": method, "params": params}, h)


def old(token, method, params=None, version=LEGACY, note=False):
    """A request as a client of an older revision sends it."""
    body = {"jsonrpc": "2.0", "method": method, "params": params or {}}
    if not note:
        body["id"] = 7
    return post(token, body, {"MCP-Protocol-Version": version} if version else {})


def tool(token, name, args=None):
    """A tool call: (failed, its data or its message)."""
    status, _, said = rpc(token, "tools/call", {"name": name, "arguments": args or {}})
    result = said.get("result") or {}
    text = "".join(c.get("text", "") for c in result.get("content") or [])
    if status != 200 or "result" not in said:
        return True, f"{status} {said.get('error')}"
    if result.get("isError"):
        return True, text
    return False, result.get("structuredContent") or {}


def error_of(reply):
    status, _, said = reply
    return status, (said.get("error") or {}).get("code")


def project(name):
    """SaveProject reports the raw node, whose id rides as __jid."""
    made = walker("SaveProject", {"name": name})
    return made.get("id") or made.get("__jid") or ""


def make_token(name, scope):
    made = walker("CreateAccessToken", {"name": name, "scope": scope})
    return made.get("token", ""), (made.get("row") or {}).get("id", ""), made


def tokens():
    return (wg.spawn("ListAccessTokens")[1] or [[]])[0]


def tokens_suite():
    made = walker("CreateAccessToken", {"name": "", "scope": "write"})
    check("a token needs a name", made.get("ok") is False and made.get("error") == "bad_name", made)
    made = walker("CreateAccessToken", {"name": "x", "scope": "admin"})
    check("a token is read or write, nothing else", made.get("ok") is False and made.get("error") == "bad_scope", made)
    write, write_id, made = make_token("gate write", "write")
    row = made.get("row") or {}
    check("CreateAccessToken shows the token once",
          made.get("ok") and write.startswith("flw_") and len(write) > 40 and row.get("last_four") == write[-4:], made)
    read, read_id, _ = make_token("gate read", "read")
    listed = tokens()
    check("ListAccessTokens lists both, oldest first, with their scopes",
          [(t.get("name"), t.get("scope")) for t in listed] == [("gate write", "write"), ("gate read", "read")], listed)
    check("  and never a token or its digest",
          write not in json.dumps(listed) and not any("token" in t or "digest" in t for t in listed), listed)
    return write, write_id, read, read_id


def access_suite(write, session):
    status, headers, said = post("", {"jsonrpc": "2.0", "id": 1, "method": "ping"})
    check("no token is 401 with a Bearer challenge",
          status == 401 and "Bearer" in headers.get("WWW-Authenticate", "") and (said.get("error") or {}).get("code") == -32001,
          (status, headers, said))
    made_up = post("flw_" + "a" * 43, {"jsonrpc": "2.0", "id": 1, "method": "ping"})
    check("a made-up token is 401", made_up[0] == 401)
    run = post("flr_" + "a" * 43, {"jsonrpc": "2.0", "id": 1, "method": "ping"})
    check("a made-up run token is 401, in the same words", run[0] == 401 and run[2] == made_up[2], run)
    check("a signed-in session's token is not an access token",
          post(session, {"jsonrpc": "2.0", "id": 1, "method": "ping"})[0] == 401)
    # The other way round: an access token is no session, so no walker takes it.
    wg.TOKEN = write
    made, listed = wg.spawn("CreateAccessToken", {"name": "self made", "scope": "write"}), wg.spawn("ListTasks")
    wg.TOKEN = session
    check("an access token is no session: a walker answers it 401, so a client cannot make itself a token",
          made[0] == 401 and not made[1] and listed[0] == 401 and not listed[1], (made[0], listed[0]))
    check("  and no token was made", "self made" not in [t.get("name") for t in tokens()])
    status, headers, _ = post(write, None, method="GET")
    check("GET is 405 and names POST", status == 405 and headers.get("Allow") == "POST", (status, headers))
    check("DELETE is 405", post(write, None, method="DELETE")[0] == 405)
    status, _, said = rpc(write, "server/discover", headers={"Origin": "https://evil.example"})
    check("another site's Origin is 403", status == 403, (status, said))
    check("the app's own Origin is taken", rpc(write, "server/discover", headers={"Origin": wg.BASE})[0] == 200)
    check("a request with no Origin is taken", rpc(write, "server/discover")[0] == 200)


def protocol_suite(token):
    status, _, said = rpc(token, "server/discover", meta=False)
    res = said.get("result") or {}
    info = (res.get("_meta") or {}).get("io.modelcontextprotocol/serverInfo") or {}
    check("server/discover names the revision, the tools capability and the server",
          status == 200 and res.get("resultType") == "complete" and MODERN in (res.get("supportedVersions") or [])
          and "tools" in (res.get("capabilities") or {}) and info.get("name") == "flowline"
          and isinstance(res.get("ttlMs"), int) and res.get("cacheScope") == "public", said)
    status, _, said = rpc(token, "tools/list")
    res = said.get("result") or {}
    names = [t.get("name") for t in res.get("tools") or []]
    check("tools/list gives the ten tools, complete, cached privately",
          status == 200 and names == READS + WRITES and res.get("resultType") == "complete"
          and res.get("cacheScope") == "private" and isinstance(res.get("ttlMs"), int), (status, names, res.get("cacheScope")))
    bad, why = tool(token, "finish_step", {"task_id": "x", "verdict": "valid", "comment": "No"})
    check("  finish_step, a coding run's own, is not listed and is refused", "finish_step" not in names
          and bad and why == "Only a coding run may use finish_step.", why)
    check("  each with a description, an object schema and annotations",
          all(t.get("description") and (t.get("inputSchema") or {}).get("type") == "object"
              and isinstance((t.get("annotations") or {}).get("readOnlyHint"), bool) for t in res.get("tools") or []))
    check("  the reads say read only, the writes do not",
          all((t["annotations"]["readOnlyHint"] is True) == (t["name"] in READS) for t in res.get("tools") or []))
    check("a missing Mcp-Method is 400 -32020", error_of(rpc(token, "tools/list", headers={"Mcp-Method": None})) == (400, -32020))
    check("an Mcp-Method that is not the method is 400 -32020",
          error_of(rpc(token, "tools/list", headers={"Mcp-Method": "tools/call"})) == (400, -32020))
    call = {"name": "get_workspace", "arguments": {}}
    check("a missing Mcp-Name is 400 -32020", error_of(rpc(token, "tools/call", call, headers={"Mcp-Name": None})) == (400, -32020))
    check("an Mcp-Name that is not the tool is 400 -32020",
          error_of(rpc(token, "tools/call", call, headers={"Mcp-Name": "get_board"})) == (400, -32020))
    wrapped = "=?base64?" + base64.b64encode(b"get_workspace").decode() + "?="
    check("an Mcp-Name in base64 is read", rpc(token, "tools/call", call, headers={"Mcp-Name": wrapped})[0] == 200)
    status, _, said = rpc(token, "tools/list", headers={"MCP-Protocol-Version": "2099-01-01"})
    err = said.get("error") or {}
    check("an unknown revision is 400 -32022 and names the ones served",
          status == 400 and err.get("code") == -32022 and MODERN in ((err.get("data") or {}).get("supported") or []), said)
    check("a request with no _meta is 400 -32602", error_of(rpc(token, "tools/list", meta=False)) == (400, -32602))
    stale = dict(META, **{"io.modelcontextprotocol/protocolVersion": LEGACY})
    check("a _meta revision that is not the header's is 400 -32020",
          error_of(rpc(token, "tools/list", {"_meta": stale}, meta=False)) == (400, -32020))
    check("an unknown method is 404 -32601", error_of(rpc(token, "resources/list")) == (404, -32601))
    check("an unknown tool is 400 -32602",
          error_of(rpc(token, "tools/call", {"name": "delete_everything", "arguments": {}})) == (400, -32602))
    check("arguments that are no object are 400 -32602",
          error_of(rpc(token, "tools/call", {"name": "get_workspace", "arguments": [1]})) == (400, -32602))
    head = {"MCP-Protocol-Version": MODERN, "Mcp-Method": "ping"}
    check("a batch is 400 -32600", error_of(post(token, None, head, raw=b'[{"jsonrpc":"2.0","id":1,"method":"ping"}]')) == (400, -32600))
    check("a body that is not JSON is 400 -32700", error_of(post(token, None, head, raw=b"{nope")) == (400, -32700))
    check("a body that is not JSON-RPC is 400 -32600", error_of(post(token, {"id": 1, "method": "ping"}, head)) == (400, -32600))
    status, _, said = post(token, {"jsonrpc": "2.0", "method": "notifications/cancelled", "params": {}},
                           {"MCP-Protocol-Version": MODERN, "Mcp-Method": "notifications/cancelled"})
    check("a notification is 202 with no body", status == 202 and said == {}, (status, said))


def legacy_suite(token):
    status, _, said = old(token, "initialize", {"protocolVersion": LEGACY, "capabilities": {},
                                                "clientInfo": {"name": "mcp-gate", "version": "1"}}, version="")
    res = said.get("result") or {}
    check("initialize answers an older client in its own revision",
          status == 200 and res.get("protocolVersion") == LEGACY and "tools" in (res.get("capabilities") or {})
          and (res.get("serverInfo") or {}).get("name") == "flowline" and "resultType" not in res, said)
    status, _, said = old(token, "initialize", {"protocolVersion": "1999-01-01"}, version="")
    check("  and one it does not know in the newest it does",
          ((said.get("result") or {}).get("protocolVersion") or "").startswith("2025-"), said)
    check("notifications/initialized is 202", old(token, "notifications/initialized", note=True)[0] == 202)
    status, _, said = old(token, "tools/list")
    res = said.get("result") or {}
    check("tools/list with no Mcp-Method header lists the tools",
          status == 200 and len(res.get("tools") or []) == 10 and "resultType" not in res, (status, said))
    status, _, said = old(token, "tools/call", {"name": "get_workspace", "arguments": {}})
    res = said.get("result") or {}
    check("tools/call answers text and structured content",
          status == 200 and res.get("isError") is False and "projects" in (res.get("structuredContent") or {})
          and json.loads(res["content"][0]["text"]) == res["structuredContent"], said)
    check("ping answers", old(token, "ping")[2].get("result") == {})
    status, _, said = old(token, "resources/list")
    check("an unknown method is a JSON-RPC error in a 200", status == 200 and (said.get("error") or {}).get("code") == -32601, (status, said))
    status, _, said = old(token, "tools/call", {"name": "nope", "arguments": {}})
    check("  and so is an unknown tool", status == 200 and (said.get("error") or {}).get("code") == -32602, (status, said))


def tools_suite(token, pid):
    bad, ws = tool(token, "get_workspace")
    steps = (ws.get("flow_line") or {}).get("steps") or [] if not bad else []
    by = {s["name"]: s["id"] for s in steps}
    check("get_workspace gives the project and the steps in order, and no people",
          not bad and ws.get("default_project_id") == pid and [p["id"] for p in ws["projects"]] == [pid]
          and "members" not in ws and [s["name"] for s in steps] == STEPS, ws)
    bad, line = tool(token, "get_flow_line")
    ready = next((s for s in line.get("steps", []) if s["name"] == "Ready"), {}) if not bad else {}
    check("get_flow_line gives each step's rules and where it leads",
          not bad and ready.get("needs_due_date") is True and by["Building"] in [n["step_id"] for n in ready.get("next", [])]
          and next(s for s in line["steps"] if s["name"] == "In review").get("needs_pull_request") is True, line)

    bad, made = tool(token, "create_task", {"title": "  From an agent  "})
    task = made.get("task") or {} if not bad else {}
    tid = task.get("id", "")
    seen = walker("GetTask", {"task_id": tid})
    check("create_task lands on the first step of the default project",
          not bad and task.get("step") == "Incoming" and task.get("project_id") == pid and seen.get("title") == "From an agent", made)
    bad, why = tool(token, "create_task", {"title": "Straight to Ready", "step_id": by["Ready"]})
    check("create_task says why a step's rule refuses it", bad and "Ready needs a due date" in why, why)
    bad, made = tool(token, "create_task", {"title": "Dated", "step_id": by["Ready"], "due_date": "2027-01-15",
                                            "priority": "High", "tags": ["api"],
                                            "notes": "First line\n\nMore.", "estimate": 3})
    dated = made.get("task") or {} if not bad else {}
    check("  and creates it with the date, on that step, with every field",
          not bad and dated.get("step") == "Ready" and dated.get("due_date") == "2027-01-15" and dated.get("priority") == "High"
          and dated.get("tags") == ["api"] and "assignee_ids" not in dated and dated.get("estimate") == 3
          and dated.get("notes") == "First line\n\nMore.", made)
    rid = walker("AddRepo", {"full_name": "mcp-org/issues-repo", "project_id": pid}).get("id", "")
    walker("SetRepoAutoIssue", {"repo_id": rid, "enabled": True})
    bad, made = tool(token, "create_task", {"title": "Wants an issue"})
    kept = made.get("task") or {} if not bad else {}
    check("create_task with no session still makes the task when its issue cannot open, and says why",
          not bad and kept.get("id") and "github_issue" not in kept
          and "GitHub is not connected." in made.get("note", ""), made)
    walker("RemoveRepo", {"repo_id": rid})
    walker("DeleteTask", {"task_id": kept.get("id", "")})
    for args, what in (({"title": " "}, "a blank title"), ({"title": "x", "due_date": "next week"}, "a date that is none"),
                       ({"title": "x", "priority": "Urgent"}, "an unknown priority"), ({"title": "x", "colour": "red"}, "an unknown argument"),
                       ({"title": "x", "assignee_ids": ["someone"]}, "a person to assign"), ({"title": 7}, "a title that is no string"),
                       ({}, "no title")):
        bad, why = tool(token, "create_task", args)
        check(f"create_task refuses {what}", bad and why and not why.startswith("400"), why)

    bad, changed = tool(token, "update_task", {"task_id": dated["id"], "notes": "Rewritten", "priority": "Low"})
    seen = walker("GetTask", {"task_id": dated["id"]})
    check("update_task changes the fields given and keeps every other",
          not bad and seen.get("notes") == "Rewritten" and seen.get("priority") == "Low" and seen.get("title") == "Dated"
          and seen.get("due_date") == "2027-01-15" and seen.get("step_id") == by["Ready"] and seen.get("tags") == ["api"]
          and seen.get("estimate") == 3 and seen.get("project_id") == pid, seen)
    bad, changed = tool(token, "update_task", {"task_id": tid, "tags": [], "title": "Renamed"})
    seen = walker("GetTask", {"task_id": tid})
    check("  an empty value clears a field", not bad and seen.get("title") == "Renamed" and seen.get("tags") == [], seen)
    bad, why = tool(token, "update_task", {"task_id": tid, "pr_link": "not a link"})
    check("update_task refuses text that is no pull request link", bad and "pull request" in why, why)
    bad, why = tool(token, "update_task", {"task_id": tid, "title": ""})
    check("  and an empty title", bad and walker("GetTask", {"task_id": tid}).get("title") == "Renamed", why)

    bad, why = tool(token, "move_task", {"task_id": tid, "step_id": by["Ready"]})
    check("move_task says why a step's rule refuses the move",
          bad and "Ready needs a due date" in why and walker("GetTask", {"task_id": tid}).get("step_id") == by["Incoming"], why)
    bad, moved = tool(token, "move_task", {"task_id": tid, "step_id": by["Building"]})
    check("move_task moves it, and the log has the move",
          not bad and moved["task"]["step"] == "Building" and walker("GetTask", {"task_id": tid}).get("step_id") == by["Building"]
          and any(r.get("activity") == "Moved to Building · Model Pilot Engineer" for r in wg.log_rows()), moved)
    check("move_task refuses a step that is none", tool(token, "move_task", {"task_id": tid, "step_id": "nowhere"})[0])

    bad, listed = tool(token, "add_checklist_item", {"task_id": tid, "text": "Write the tests"})
    items = (listed.get("task") or {}).get("checklist") or [] if not bad else []
    check("add_checklist_item adds the item", not bad and [i["text"] for i in items] == ["Write the tests"] and items[0]["done"] is False, listed)
    bad, listed = tool(token, "set_checklist_item", {"task_id": tid, "item_id": items[0]["id"], "done": True, "text": "Write the gate"})
    after = (listed.get("task") or {}).get("checklist") or [] if not bad else []
    check("set_checklist_item ticks and rewords it", not bad and after == [{"id": items[0]["id"], "text": "Write the gate", "done": True}], listed)
    check("  and refuses an item that is none", tool(token, "set_checklist_item", {"task_id": tid, "item_id": "none", "done": True})[0])

    bad, got = tool(token, "get_task", {"task_id": tid})
    check("get_task gives the task in full", not bad and got["task"]["title"] == "Renamed" and got["task"]["checklist"] == after, got)
    bad, why = tool(token, "get_task", {"task_id": "no-such-task"})
    check("get_task says a task is not there", bad and "No task" in why, why)
    bad, found = tool(token, "list_tasks", {"q": "renamed"})
    check("list_tasks finds a task by its title", not bad and [t["id"] for t in found["tasks"]] == [tid] and found["tasks"][0].get("checklist") == "1/1", found)
    bad, every = tool(token, "list_tasks", {"scope": "all", "page_size": 1})
    total = walker("ListTasks", {"scope": "all"}).get("total")
    check("list_tasks pages, with the walker's total", not bad and every["total"] == total == 2 and len(every["tasks"]) == 1 and every["has_more"], every)
    bad, there = tool(token, "list_tasks", {"step_id": by["Building"], "project_id": pid})
    check("list_tasks filters by step and project", not bad and [t["id"] for t in there["tasks"]] == [tid], there)
    check("list_tasks refuses a page size over 100", tool(token, "list_tasks", {"page_size": 101})[0])
    bad, board = tool(token, "get_board")
    groups = {s["name"]: [t["id"] for t in s["tasks"]] for s in board.get("steps", [])} if not bad else {}
    check("get_board groups the project's tasks by step",
          not bad and board["project"]["id"] == pid and list(groups) == STEPS and groups["Building"] == [tid]
          and groups["Ready"] == [dated["id"]], board)
    return tid, by


def read_only_suite(read, tid, by):
    status, _, said = rpc(read, "tools/list")
    names = [t.get("name") for t in (said.get("result") or {}).get("tools") or []]
    check("a read token is listed the reads only", names == READS, names)
    bad, got = tool(read, "get_task", {"task_id": tid})
    check("  it reads", not bad and got["task"]["id"] == tid, got)
    for name, args in (("create_task", {"title": "No"}), ("update_task", {"task_id": tid, "title": "No"}),
                       ("move_task", {"task_id": tid, "step_id": by["Design"]}),
                       ("add_checklist_item", {"task_id": tid, "text": "No"}),
                       ("set_checklist_item", {"task_id": tid, "item_id": "x", "done": False})):
        bad, why = tool(read, name, args)
        check(f"  it may not {name}", bad and "read only" in why, why)
    seen = walker("GetTask", {"task_id": tid})
    check("  and nothing it tried was written",
          seen.get("title") == "Renamed" and seen.get("step_id") == by["Building"] and len(seen.get("checklist") or []) == 1
          and walker("ListTasks", {"scope": "all"}).get("total") == 2, seen)


def isolation_suite(a_token, a_token_id, a_tid, a_pid, a_by):
    """A second workspace: nothing of it is reached with the first's token,
    nothing of the first with its own."""
    wg.login("mcp-b")
    b_pid = project("Other project")
    walker("SeedWorkspace")
    b_step = next(s["id"] for s in (wg.spawn("GetFlowLine", {"project_id": b_pid})[1] or [[]])[0] if s["name"] == "Building")
    b_tid = walker("CreateTask", {"title": "Theirs alone", "project_id": b_pid}).get("id", "")
    b_token, _, _ = make_token("b write", "write")
    check("the second workspace has a task and a token of its own", bool(b_tid and b_token and b_step))
    check("  and is not listed the first's tokens", [t.get("name") for t in tokens()] == ["b write"], tokens())
    check("  and cannot revoke one of them", walker("RevokeAccessToken", {"token_id": a_token_id}).get("ok") is False)

    bad, ws = tool(a_token, "get_workspace")
    check("the first token still works, and its workspace names nothing of the second",
          not bad and "Other project" not in json.dumps(ws), ws)
    for name, args in (("get_task", {"task_id": b_tid}), ("update_task", {"task_id": b_tid, "title": "Taken"}),
                       ("move_task", {"task_id": b_tid, "step_id": a_by["Building"]}),
                       ("move_task", {"task_id": a_tid, "step_id": b_step}),
                       ("add_checklist_item", {"task_id": b_tid, "text": "Taken"}),
                       ("set_checklist_item", {"task_id": b_tid, "item_id": "x", "done": True}),
                       ("create_task", {"title": "Planted", "project_id": b_pid}),
                       ("create_task", {"title": "Planted", "step_id": b_step}),
                       ("list_tasks", {"project_id": b_pid})):
        bad, why = tool(a_token, name, args)
        check(f"  {name} {sorted(args)} reaches nothing of the second", bad and "Theirs" not in str(why), why)
    for args in ({"step_id": b_step, "scope": "all"}, {"q": "Theirs", "scope": "all"}):
        bad, found = tool(a_token, "list_tasks", args)
        check(f"  list_tasks {sorted(args)} finds nothing of the second", not bad and found["tasks"] == [], found)
    bad, board = tool(a_token, "get_board", {"project_id": b_pid})
    check("  get_board with the second's project answers the first's own",
          not bad and board["project"]["id"] == a_pid and "Theirs" not in json.dumps(board), board)
    seen = walker("GetTask", {"task_id": b_tid})
    check("the second's task is as it was",
          seen.get("title") == "Theirs alone" and not seen.get("checklist") and walker("ListTasks", {"scope": "all"}).get("total") == 1, seen)
    bad, mine = tool(b_token, "list_tasks", {"scope": "all"})
    check("the second token reads its own workspace only", not bad and [t["id"] for t in mine["tasks"]] == [b_tid], mine)
    check("  and reaches nothing of the first", tool(b_token, "get_task", {"task_id": a_tid})[0])


def main() -> int:
    if not check("server ready within timeout", wg.wait_ready()):
        return 2
    session = wg.login("mcp-a")
    pid = project("MCP project")
    walker("SeedWorkspace")
    check("a workspace with a project and a flow line", bool(pid))

    write, write_id, read, read_id = tokens_suite()
    protocol, _, _ = make_token("gate protocol", "write")
    access_suite(protocol, session)
    protocol_suite(protocol)
    legacy_suite(protocol)
    tid, by = tools_suite(write, pid)
    read_only_suite(read, tid, by)
    used = {t.get("name"): t.get("last_used_at") for t in tokens()}
    check("a token's last use is stamped", bool(used.get("gate write")) and bool(used.get("gate read")), used)

    # The limit is counted for each token, so a token of its own.
    spare, _, _ = make_token("gate limit", "read")
    codes = [old(spare, "ping")[0] for _ in range(125)]
    status, headers, _ = old(spare, "ping")
    check("a token's calls are limited to 120 a minute, then 429 with Retry-After",
          codes[:120] == [200] * 120 and codes[120:] == [429] * 5 and status == 429 and int(headers.get("Retry-After", "0")) > 0,
          (codes.count(200), codes.count(429), status))
    check("  another token is not held up", old(write, "ping")[0] == 200)

    isolation_suite(write, write_id, tid, pid, by)

    wg.TOKEN = session
    check("RevokeAccessToken forgets the token", walker("RevokeAccessToken", {"token_id": read_id}).get("ok") is True)
    check("  a revoked token is 401 at once", rpc(read, "tools/list")[0] == 401)
    check("  the others still work, and the list is one shorter",
          rpc(write, "tools/list")[0] == 200 and "gate read" not in [t.get("name") for t in tokens()], tokens())
    check("  revoking it again reports nothing to revoke", walker("RevokeAccessToken", {"token_id": read_id}).get("ok") is False)

    print(f"\n{len(wg.FAILS)} failed" if wg.FAILS else "\nall MCP checks passed")
    return 1 if wg.FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
