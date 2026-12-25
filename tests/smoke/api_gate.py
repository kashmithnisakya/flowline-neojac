#!/usr/bin/env python3
"""Smoke test against a running `neojac run flowline` server: the API rejects
anonymous calls, and a fresh account can register, sign in and drive the core
walkers, including a role name typed in two cases and a burst of concurrent
reads. Usage: api_gate.py [base_url]"""
import json
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
from collections import Counter
from datetime import date, timedelta
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
# A clean boot on a CI runner has taken about 7 minutes since jac 0.38.
READY_TIMEOUT = 600
TOKEN = ""
FAILS: list[str] = []
# The accounts plugin takes 10 registrations from one client address in 15
# minutes, and a gate makes more. The server is started with
# JAC_TRANSPORT_CLIENT_HEADER=x-gate-client, so each account this gate makes
# comes from an address of its own.
CLIENT = "10.0.0.1"


def new_client():
    global CLIENT
    CLIENT = "10." + ".".join(str(b) for b in uuid.uuid4().bytes[:3])

REPO = Path(__file__).resolve().parents[2]
SPACE = "api"


def endpoints() -> dict:
    # Every walker the server declares, by the module that declares it: a
    # walker is served at /__jac/spawn/<space>/<module>/<name>.
    found = {}
    for path in sorted((REPO / "services").rglob("*.jac")):
        if path.name.endswith((".impl.jac", ".test.jac")):
            continue
        module = ".".join(path.relative_to(REPO).with_suffix("").parts)
        for name in re.findall(r"^walker(?::\w+)?\s+(\w+)", path.read_text(), re.M):
            found[name] = module
    return found


ENDPOINTS = endpoints()


def req(method, path, body=None, accept="application/json"):
    headers = {"Accept": accept}
    data = None
    if body is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(body).encode()
    if TOKEN:
        headers["Authorization"] = f"Bearer {TOKEN}"
    headers["X-Gate-Client"] = CLIENT
    r = urllib.request.Request(BASE + path, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(r, timeout=90) as resp:
            return resp.status, resp.headers.get("content-type", ""), resp.read()
    except urllib.error.HTTPError as e:
        return e.code, e.headers.get("content-type", ""), e.read()


def check(name, ok, detail=""):
    print(("ok   " if ok else "FAIL ") + name + (f"  [{detail}]" if detail and not ok else ""))
    if not ok:
        FAILS.append(name)
    return ok


def find_key(obj, *keys):
    # First value under any of the given keys, searching nested dicts.
    if isinstance(obj, dict):
        for k in keys:
            if k in obj and obj[k]:
                return obj[k]
        for v in obj.values():
            hit = find_key(v, *keys)
            if hit:
                return hit
    if isinstance(obj, list):
        for v in obj:
            hit = find_key(v, *keys)
            if hit:
                return hit
    return None


def walker(name, body=None):
    module = ENDPOINTS.get(name, "unknown")
    status, _, raw = req("POST", f"/__jac/spawn/{SPACE}/{module}/{name}", {"fields": body or {}})
    try:
        payload = json.loads(raw)
    except ValueError:
        payload = {"raw": raw[:300].decode(errors="replace")}
    data = payload.get("data") if isinstance(payload, dict) else None
    # A walker that declares its reports' type carries them among its fields;
    # one that does not carries them beside the fields.
    reports = None
    if isinstance(data, dict):
        reports = data.get("reports")
        if reports is None and isinstance(data.get("fields"), dict):
            reports = data["fields"].get("reports")
    return status, payload, reports or []


def report(name, body=None):
    # The first report of a walker, or {} / [] when it reports nothing.
    _, _, reports = walker(name, body)
    return reports[0] if reports else {}


STATUS_KIND = {"Backlog": "start", "In Progress": "active", "Review": "handoff",
               "Changes Requested": "active", "Done": "done", "Blocked": "blocked"}


def done_day(t):
    # The rule in services/util.jac: done_at, else updated_at, never before created.
    day = (t.get("done_at") or t.get("updated_at") or "")[:10]
    made = (t.get("created_at") or "")[:10]
    return made if made and day < made else day


def moved_to_done(t):
    return t.get("status") == "Done" and not (t.get("done_at") and t.get("done_at") == t.get("created_at"))


def all_rows():
    rows, page = [], 1
    while True:
        pg = report("ListTasks", {"scope": "all", "page": page, "page_size": 100})
        rows.extend(pg.get("rows", []))
        if not pg.get("has_more"):
            return rows
        page += 1


def board_rows(project_id=""):
    # One project's board (the default project when none is named), with
    # the project the server scoped it to.
    rows, page, older, cats, scoped = [], 1, None, None, None
    while True:
        b = report("BoardSnapshot", {"page": page, "page_size": 500, "project_id": project_id})
        rows.extend(b.get("rows", []))
        older, cats, scoped = b.get("older"), b.get("categories"), b.get("project_id")
        if not b.get("has_more"):
            return rows, older, cats, scoped
        page += 1


def brute_force(rows, steps, project_ids, today, cutoff, weeks):
    # Everything the aggregators report, recomputed from the all-scope rows.
    working = [t for t in rows if t["status"] != "Done" or done_day(t) >= cutoff]
    open_rows = [t for t in rows if t["status"] != "Done"]
    exp = {
        "open": len(open_rows),
        "blocked": sum(1 for t in open_rows if t["status"] == "Blocked"),
        "overdue": sum(1 for t in open_rows if t["due_date"] and t["due_date"] < today),
        "categories": sorted({t["category"] for t in rows if t["category"]}),
        "working": len(working),
        "older": len(rows) - len(working),
        "done": sum(1 for t in rows if t["status"] == "Done"),
        "attention": sum(1 for t in open_rows if t["status"] == "Blocked" or (t["due_date"] and t["due_date"] < today)),
        "all": len(rows),
        "board_ids": sorted(t["id"] for t in working),
    }
    exp["projects"] = {pid: {
        "total": sum(1 for t in rows if t["project_id"] == pid),
        "done": sum(1 for t in rows if t["project_id"] == pid and t["status"] == "Done"),
        "blocked": sum(1 for t in open_rows if t["project_id"] == pid and t["status"] == "Blocked"),
        "active": sum(1 for t in open_rows if t["project_id"] == pid and t["status"] in ("In Progress", "Review", "Changes Requested")),
    } for pid in project_ids}

    def slot(day):
        found = -1
        for i, w in enumerate(weeks):
            if day and day >= w:
                found = i
        return found
    added = [0] * len(weeks)
    finished = [0] * len(weeks)
    scope_before = done_before = 0
    for t in rows:
        if t["status"] == "Done" and not moved_to_done(t):
            continue
        s = slot(t["created_at"][:10])
        if s < 0:
            scope_before += 1
        else:
            added[s] += 1
        if t["status"] == "Done":
            s = slot(done_day(t))
            if s < 0:
                done_before += 1
            else:
                finished[s] += 1
    scope, done = [], []
    for i in range(len(weeks)):
        scope_before += added[i]
        done_before += finished[i]
        scope.append(scope_before)
        done.append(done_before)
    exp["history"] = {"added": added, "finished": finished, "scope": scope, "done": done}
    known = [s["id"] for s in steps]
    first_of_kind = {}
    for s in steps:
        first_of_kind.setdefault(s["kind"], s["id"])
    counts = {s["id"]: 0 for s in steps}
    for t in working:
        landing = t["step_id"] if t["step_id"] in known else first_of_kind.get(STATUS_KIND.get(t["status"], "active"), "")
        if landing:
            counts[landing] += 1
    exp["step_counts"] = counts
    return exp


def assert_parity(label, project_ids, expected_links):
    # Every aggregator against a brute-force pass over ListTasks(scope="all").
    from datetime import datetime, timedelta, timezone
    now = datetime.now(timezone.utc)
    today = now.strftime("%Y-%m-%d")
    cutoff = (now - timedelta(days=7)).strftime("%Y-%m-%d")
    rows = all_rows()
    counts = report("TaskCounts")
    history = report("TaskHistory")
    # The flow line counts one project, like the board: per project, then
    # summed against the brute-force pass over every row.
    lines = {pid: report("GetFlowLine", {"with_counts": True, "project_id": pid}) or [] for pid in project_ids}
    steps = lines[project_ids[0]]
    weeks = history.get("weeks", [])
    exp = brute_force(rows, steps, project_ids, today, cutoff, weeks)
    ok_links = all(t["project_id"] == expected_links[t["id"]] for t in rows if t["id"] in expected_links)
    check(f"{label}: rows carry their project and no person", ok_links and len(rows) == len(expected_links)
          and not any(k in t for t in rows for k in ("assignee_ids", "assignee_names", "reviewer_id", "reviewer_name")),
          f"{[(t['title'], t['project_id']) for t in rows]}")
    check(f"{label}: TaskCounts open/blocked/overdue/categories",
          (counts.get("open"), counts.get("blocked"), counts.get("overdue"), counts.get("categories"))
          == (exp["open"], exp["blocked"], exp["overdue"], exp["categories"]),
          f"{counts.get('open'), counts.get('blocked'), counts.get('overdue'), counts.get('categories')} vs {exp['open'], exp['blocked'], exp['overdue'], exp['categories']}")
    got_projects = {p["project_id"]: {k: p[k] for k in ("total", "done", "blocked", "active")} for p in counts.get("projects", [])}
    check(f"{label}: TaskCounts per-project tallies", got_projects == exp["projects"], f"{got_projects} vs {exp['projects']}")
    check(f"{label}: TaskCounts counts no person", "members" not in counts, sorted(counts))
    # Done per week comes from the weekly counts, so it must match both the
    # brute-force pass and TaskHistory's last four weeks, and the Overview
    # must answer the same numbers as TaskCounts.
    check(f"{label}: TaskCounts done_by_week equals the brute-force weeks",
          bool(weeks) and counts.get("done_by_week") == exp["history"]["finished"][-4:],
          f"{counts.get('done_by_week')} vs {exp['history']['finished'][-4:]}")
    snap = report("OverviewSnapshot", {"attention_size": 1}).get("counts", {})

    def keyed(totals, field, key):
        return {row[key]: {k: v for k, v in row.items() if not k.startswith("_")} for row in totals.get(field, [])}
    same = {k: snap.get(k) == counts.get(k) for k in ("open", "overdue", "blocked", "done_by_week")}
    same["projects"] = keyed(snap, "projects", "project_id") == keyed(counts, "projects", "project_id")
    check(f"{label}: OverviewSnapshot counts equal TaskCounts", all(same.values()), f"{same}")
    brows, older, cats = [], 0, None
    for pid in project_ids:
        rows_p, older_p, cats, scoped = board_rows(pid)
        brows.extend(rows_p)
        older += older_p
        check(f"{label}: BoardSnapshot scopes to the project it was asked for",
              scoped == pid and all(r["project_id"] == pid for r in rows_p), (scoped, pid, len(rows_p)))
    check(f"{label}: BoardSnapshot rows, older and categories, summed over the projects",
          sorted(r["id"] for r in brows) == exp["board_ids"] and older == exp["older"] and cats == exp["categories"],
          f"{len(brows), older, cats} vs {len(exp['board_ids']), exp['older'], exp['categories']}")
    first_rows, first_older, _, scoped = board_rows("")
    check(f"{label}: BoardSnapshot with no project opens on the earliest-created one",
          scoped == project_ids[0] and sorted(r["id"] for r in first_rows) == sorted(r["id"] for r in brows if r["project_id"] == project_ids[0]),
          (scoped, project_ids[0], len(first_rows)))
    foreign_rows, _, _, scoped = board_rows("n:Project:00000000-0000-4000-8000-000000000000")
    check(f"{label}: BoardSnapshot with an unknown project falls back to the default project",
          scoped == project_ids[0] and len(foreign_rows) == len(first_rows), (scoped, len(foreign_rows)))
    got_history = {k: history.get(k) for k in ("added", "finished", "scope", "done")}
    check(f"{label}: TaskHistory added/finished/scope/done", got_history == exp["history"], f"{got_history} vs {exp['history']}")
    got_counts = {}
    for pid in project_ids:
        for s in lines[pid]:
            got_counts[s["id"]] = got_counts.get(s["id"], 0) + s["task_count"]
    check(f"{label}: GetFlowLine step counts, summed over the projects", got_counts == exp["step_counts"] and len(steps) > 0, f"{got_counts} vs {exp['step_counts']}")
    for pid in project_ids:
        want = {s["id"]: s["task_count"] for s in lines[pid]}
        road = report("RoadmapSnapshot", {"project_id": pid}).get("counts")
        check(f"{label}: RoadmapSnapshot's line counts equal the flow line's", road == want, f"{road} vs {want}")
    default_line = report("GetFlowLine", {"with_counts": True}) or []
    check(f"{label}: GetFlowLine with no project counts the earliest-created one",
          [(s["id"], s["task_count"]) for s in default_line] == [(s["id"], s["task_count"]) for s in steps], (default_line, steps))
    # The titles ride on the flow line so the page's close zoom makes no
    # request: per step and project, the first two rows the panel would page.
    for pid in project_ids:
        got_titles = {s["id"]: s.get("task_titles") for s in lines[pid]}
        exp_titles = {s["id"]: [t["title"] for t in (report("ListStepTasks", {"step_id": s["id"], "page_size": 2, "project_id": pid}) or {}).get("rows", [])]
                      for s in lines[pid]}
        check(f"{label}: GetFlowLine step titles are the panel's first two", got_titles == exp_titles, f"{got_titles} vs {exp_titles}")
    totals = {sc: report("ListTasks", {"scope": sc, "page_size": 1}) for sc in ("working", "older", "done", "attention", "all")}
    got_totals = {sc: totals[sc].get("total") for sc in totals}
    exp_totals = {sc: exp[sc] for sc in totals}
    check(f"{label}: ListTasks totals per scope", got_totals == exp_totals and totals["working"].get("older") == exp["older"],
          f"{got_totals} older={totals['working'].get('older')} vs {exp_totals} older={exp['older']}")
    # scope_total is the scope's unfiltered count on every page, so a filtered
    # view says "N of M" without a second call: with no filter it equals total,
    # under a project or category filter (pushed into the query) it is still
    # the whole scope.
    plain = {sc: totals[sc].get("scope_total") for sc in totals}
    check(f"{label}: ListTasks scope_total equals total on an unfiltered page", plain == exp_totals, f"{plain} vs {exp_totals}")
    narrowed = {}
    for sc in totals:
        narrowed[sc + "/project"] = report("ListTasks", {"scope": sc, "project_id": project_ids[0], "page_size": 1}).get("scope_total")
        if exp["categories"]:
            narrowed[sc + "/category"] = report("ListTasks", {"scope": sc, "category": exp["categories"][0], "page_size": 1}).get("scope_total")
    want = {k: exp_totals[k.split("/")[0]] for k in narrowed}
    check(f"{label}: ListTasks scope_total under a project or category filter is the whole scope", narrowed == want, f"{narrowed} vs {want}")


def parity_suite(project_id, tag):
    # Tasks across statuses, projects and categories, some created
    # Done and some moved there, then deletes and a re-parent; the counters
    # and the pushed readers must agree with a brute-force pass each time.
    steps = report("SeedWorkspace") or []
    by_kind = {}
    for s in steps:
        # The first step of each kind with no entry rule, so every planned row lands.
        if not s["needs_due_date"] and not s["needs_pr"]:
            by_kind.setdefault(s["kind"], s["id"])
    check("parity: the Software team line is seeded", len(steps) == 7, str(steps)[:200])
    review = next((s for s in steps if s["name"] == "In review"), {})
    check("parity: In review's way back fires on changes requested",
          "changes_requested" in review.get("next_triggers", []), review)
    p2 = report("SaveProject", {"name": "CI Parity", "description": ""})
    p2_id = str(find_key(p2, "id", "__jid") or "")
    check("parity: second project", bool(p2_id))
    links = {}
    plan = [
        ("open backlog", "Docs", "Backlog", "", project_id, ""),
        ("open doing", "Docs", "In Progress", by_kind.get("active", ""), project_id, ""),
        ("open review", "Infra", "Review", by_kind.get("handoff", ""), p2_id, ""),
        ("blocked overdue", "Infra", "Blocked", "", p2_id, "2020-01-01"),
        ("open overdue", "Ops", "In Progress", "", p2_id, "2020-01-01"),
        ("seeded done", "Ops", "Done", "", project_id, ""),
        ("seeded done two", "Docs", "Done", by_kind.get("done", ""), p2_id, ""),
        ("to move one", "Infra", "Backlog", by_kind.get("start", ""), project_id, ""),
        ("to move two", "Ops", "In Progress", "", p2_id, ""),
        ("to delete open", "Gone", "Backlog", "", project_id, ""),
        ("to delete done", "Gone", "Done", "", p2_id, ""),
        ("to rehome", "Docs", "Review", "", project_id, ""),
    ]
    made = {}
    for title, cat, status, step, pid, due in plan:
        t = report("CreateTask", {"title": f"{title} {tag}", "category": cat, "status": status, "step_id": step,
                                  "project_id": pid, "due_date": due, "priority": "Medium"})
        tid = str(t.get("id") or "")
        made[title] = t
        links[tid] = pid
    check("parity: every planned task was created", all(t.get("id") for t in made.values()), str(len(made)))
    for title in ("to move one", "to move two"):
        mv = report("MoveTask", {"task_id": made[title]["id"], "status": "Done"})
        check(f"parity: '{title}' moved to Done", mv.get("status") == "Done" and mv.get("done_at") != mv.get("created_at"), str(mv)[:160])
    first_task = report("ListTasks", {"scope": "all", "q": f"CI task {tag}", "page_size": 1}).get("rows", [{}])[0]
    if first_task.get("id"):
        links[first_task["id"]] = project_id
    assert_parity("parity before", [project_id, p2_id], links)
    for title in ("to delete open", "to delete done"):
        gone = report("DeleteTask", {"task_id": made[title]["id"]})
        check(f"parity: '{title}' deleted", gone.get("deleted") == made[title]["id"], str(gone))
        links.pop(made[title]["id"], None)
    row = made["to rehome"]
    moved = report("UpdateTask", {"task_id": row["id"], "title": row["title"], "category": "Moved", "tags": [], "estimate": 0,
                                  "priority": row["priority"], "status": row["status"], "step_id": row["step_id"], "due_date": "",
                                  "start_date": "", "notes": "", "issue_link": "", "pr_link": "",
                                  "review_due": "", "project_id": p2_id})
    check("parity: re-parented task reports its new project",
          moved.get("project_id") == p2_id, str(moved)[:200])
    links[row["id"]] = p2_id
    assert_parity("parity after deletes and a re-parent", [project_id, p2_id], links)
    log_wording_check(project_id, steps, tag)


def log_wording_check(project_id, steps, tag):
    # A new task's first line names the step the org calls it, as a move's does,
    # not the status behind it ("In Progress").
    doing = next(s for s in steps if s["name"] == "Building")
    task = report("CreateTask", {"title": f"Log wording {tag}", "project_id": project_id, "step_id": doing["id"]})
    today = date.fromisoformat(time.strftime("%Y-%m-%d", time.gmtime()))
    rows = report("ListLogEntries", {"task_id": task.get("id", ""), "from_date": (today - timedelta(days=1)).isoformat(),
                                     "to_date": (today + timedelta(days=1)).isoformat()}).get("rows", [])
    check("log: a new task is added to its step by name", [r.get("activity") for r in rows] == ["Added to Building"], rows)
    # A task with no step, moved by its status alone, is logged on the step the board
    # shows it on, never on the status behind it (#43: "Moved to In Progress").
    loose = report("CreateTask", {"title": f"Log wording loose {tag}", "project_id": project_id})
    moved = report("MoveTask", {"task_id": loose.get("id", ""), "status": "In Progress"})
    rows = report("ListLogEntries", {"task_id": loose.get("id", ""), "from_date": (today - timedelta(days=1)).isoformat(),
                                     "to_date": (today + timedelta(days=1)).isoformat()}).get("rows", [])
    said = sorted(str(r.get("activity") or "").split(" · ")[0] for r in rows)
    check("log: a task with no step is named by the step the board shows it on",
          not moved.get("step_id") and said == ["Added to Incoming", "Moved to Building"], f"{moved.get('step_id')!r} {said}")


def log_pages(body):
    # Every page of one ListLogEntries read, in order.
    pages = []
    for page in range(1, 51):
        got = report("ListLogEntries", {**body, "page": page})
        pages.append(got)
        if not got.get("has_more"):
            break
    return pages


def entry_id(row):
    return find_key(row, "id", "__jid")


def log_paging_suite(project_id, tag):
    # The log pages in the store: whole days are skipped on their counts and
    # a day answers its slice by a unique key. Task events are its only
    # writer, so the gate makes a few; pages must partition the range in one
    # order at any page size.
    span = {"from_date": "2020-01-01", "to_date": "2030-12-31"}
    for i in range(3):
        made = report("CreateTask", {"title": f"Log probe {tag} #{i}", "project_id": project_id})
        report("MoveTask", {"task_id": made.get("id", ""), "status": "In Progress"})
    whole = report("ListLogEntries", {**span, "page_size": 500})
    rows = whole.get("rows", [])
    ids = [entry_id(r) for r in rows]
    total = whole.get("total")
    check("log: one page holds the range and total counts it",
          total == len(ids) and total >= 6 and not whole.get("has_more"), f"{total} {len(ids)}")
    check("log: newest day first, newest stamp first within a day",
          all((a["date"], a.get("at", "")) >= (b["date"], b.get("at", "")) for a, b in zip(rows, rows[1:])),
          str([(r["date"], r.get("at")) for r in rows][:8]))
    for size in (1, 2, 4):
        pages = log_pages({**span, "page_size": size})
        paged = [entry_id(r) for p in pages for r in p.get("rows", [])]
        check(f"log: pages of {size} partition the range in the one-page order", paged == ids,
              f"{len(paged)} rows vs {len(ids)}")
        check(f"log: pages of {size} all report the same total", all(p.get("total") == total for p in pages),
              str([p.get("total") for p in pages]))
    past = report("ListLogEntries", {**span, "page": 999, "page_size": 2})
    check("log: a page past the end is empty", past.get("rows") == [] and not past.get("has_more")
          and past.get("total") == total, str(past)[:160])
    clamp = report("ListLogEntries", {**span, "page_size": 100000})
    check("log: page_size clamps to 500", clamp.get("page_size") == 500, str(clamp.get("page_size")))
    moved = Counter(r.get("task_id") for r in rows if r.get("task_id"))
    task_id = moved.most_common(1)[0][0] if moved else ""
    mine = [entry_id(r) for r in rows if r.get("task_id") == task_id]
    only = report("ListLogEntries", {**span, "task_id": task_id, "page_size": 500})
    check("log: task_id keeps that task's rows, in the range's order",
          bool(task_id) and [entry_id(r) for r in only.get("rows", [])] == mine and only.get("total") == len(mine),
          f"{task_id} {len(mine)}")


def log_counts_suite(project_id, tag):
    # The Overview's log numbers come from the days' tallies, kept on write.
    # They must equal a count of the entries themselves after new task
    # events, and the blocked reason comes from the task's own Blocked line.
    today = date.fromisoformat(time.strftime("%Y-%m-%d", time.gmtime()))
    monday = today - timedelta(days=today.weekday())
    starts = [(monday - timedelta(days=7 * (3 - i))).isoformat() for i in range(4)]
    days = [(monday + timedelta(days=i)).isoformat() for i in range(7)]
    window = {"monday": monday.isoformat(), "from_date": (today - timedelta(days=14)).isoformat(),
              "attention_size": 50}

    def parity(label):
        rows = [r for p in log_pages({"from_date": starts[0], "to_date": days[6], "page_size": 500}) for r in p.get("rows", [])]
        by_week = [sum(1 for r in rows if starts[i] <= r["date"] < (starts[i + 1] if i < 3 else days[6] + "~")) for i in range(4)]
        by_day = [sum(1 for r in rows if r["date"] == d) for d in days]
        got = report("OverviewSnapshot", window).get("logs", {})
        check(f"log counts: {label} equal a count of the entries",
              got.get("by_week") == by_week and got.get("by_day") == by_day,
              f"{got.get('by_week')} vs {by_week}; {got.get('by_day')} vs {by_day}")

    parity("before this suite's writes")
    task = report("CreateTask", {"title": f"Blocked probe {tag}", "priority": "High", "project_id": project_id})
    report("MoveTask", {"task_id": task.get("id", ""), "status": "Blocked"})
    report("SetMoveInfo", {"task_id": task.get("id", ""), "note": f"waiting on keys {tag}"})
    parity("after a move and its note")
    rows = [r for p in log_pages({"from_date": starts[0], "to_date": days[6], "page_size": 500}) for r in p.get("rows", [])]
    check("log: the period's lines name no person", not any(r.get("member_name") for r in rows),
          str([r.get("member_name") for r in rows][:5]))
    snap = report("OverviewSnapshot", window)
    item = next((b for b in snap.get("blocked", []) if b.get("task_id") == task.get("id")), {})
    check("overview: a blocked task's reason is the note on its Blocked line",
          item.get("reason") == f"waiting on keys {tag}" and item.get("since") == today.isoformat(), str(item)[:200])
    moved = [t for t in report("ListTasks", {"scope": "done", "page_size": 500}).get("rows", [])
             if t.get("done_at", "")[:10] in days and t.get("done_at") != t.get("created_at")]
    by_day = [sum(1 for t in moved if t["done_at"][:10] == d) for d in days]
    check("overview: done per day counts this week's moves to Done",
          snap.get("counts", {}).get("done_by_day") == by_day, f"{snap.get('counts', {}).get('done_by_day')} vs {by_day}")


def history_pages_suite(project_id):
    # An unfiltered history page in updated order is cut in the store. At any
    # page size its pages must be the full history in (updated desc, id asc)
    # order, whole workspace or under a project, with totals from the tallies.
    rows = all_rows()

    def expected(keep):
        picked = sorted((r for r in rows if keep(r)), key=lambda r: r["id"])
        return [r["id"] for r in sorted(picked, key=lambda r: r["updated_at"], reverse=True)]

    def paged(body):
        pages, page = [], 1
        while page <= 200:
            got = report("ListTasks", {**body, "page": page})
            pages.append(got)
            if not got.get("has_more"):
                break
            page += 1
        return [r["id"] for p in pages for r in p.get("rows", [])], pages

    newest = {"sort": "updated", "sort_dir": "desc"}
    cases = [
        ("all", {"scope": "all", **newest}, lambda r: True, len(rows)),
        ("done", {"scope": "done"}, lambda r: r["status"] == "Done", sum(1 for r in rows if r["status"] == "Done")),
        ("all under a project", {"scope": "all", "project_id": project_id, **newest},
         lambda r: r["project_id"] == project_id, len(rows)),
    ]
    for label, body, keep, scope_total in cases:
        want = expected(keep)
        for size in (1, 3):
            ids, pages = paged({**body, "page_size": size})
            check(f"history: '{label}' pages of {size} are the history in updated order", ids == want,
                  f"{len(ids)} rows vs {len(want)}")
            check(f"history: '{label}' pages of {size} say total {len(want)} of {scope_total}",
                  all(p.get("total") == len(want) and p.get("scope_total") == scope_total for p in pages),
                  str([(p.get("total"), p.get("scope_total")) for p in pages][:4]))


def history_store_suite(project_id):
    # The history scopes page in the store for every sort and filter but a
    # search or a tag. Each page run must equal a Python sort of the whole
    # history (ties by id), with totals, across titles that differ only in
    # case, accents and punctuation; a search takes the loaded path.
    far, rank = "9999-12-31", {"High": 0, "Medium": 1, "Low": 2}
    titles = ["alpha", "Alpha-2", "ábaco", "Zeta", "zeta!", "émile", "Émile", "beta", "Beta",
              "_under", "123 go", "ümlaut", "alpha"]
    cats = ["bug", "Bug", "Feature", "", "feature"]
    for i, title in enumerate(titles):
        t = report("CreateTask", {
            "title": title, "category": cats[i % 5], "priority": ["High", "Medium", "Low"][i % 3],
            "due_date": "" if i % 3 == 0 else f"2026-10-{10 + i:02d}", "estimate": [0.0, 1.5, 3.0][i % 3],
            "project_id": project_id})
        if i % 3 == 1:
            report("MoveTask", {"task_id": t.get("id", ""), "status": "Done"})
        elif i % 5 == 2:
            report("MoveTask", {"task_id": t.get("id", ""), "status": "Blocked"})
    rows = all_rows()
    tallied = sum(p["total"] for p in report("TaskCounts").get("projects", []))
    check("store history: the paged history holds every task once",
          len(rows) == tallied == len({r["id"] for r in rows}), f"{len(rows)} rows, {tallied} tallied")
    steps = report("GetFlowLine", {"with_counts": False}) or []
    order = sorted(sorted(steps, key=lambda s: s["sort_order"]), key=lambda s: s["x"])
    keys = [s["id"] for s in order]
    first_kind = {}
    for i, s in enumerate(order):
        first_kind.setdefault(s["kind"], i)

    def column(r):
        if r["step_id"] in keys:
            return keys.index(r["step_id"])
        return first_kind.get(STATUS_KIND.get(r["status"], "active"), 0)
    key_of = {
        "title": lambda r: r["title"].lower(), "category": lambda r: r["category"].lower(),
        "priority": lambda r: rank.get(r["priority"], 1), "estimate": lambda r: r["estimate"],
        "due": lambda r: r["due_date"] or far, "created": lambda r: r["created_at"],
        "updated": lambda r: r["updated_at"],
    }

    def expected(keep, sort, desc, scope):
        out = sorted((r for r in rows if keep(r)), key=lambda r: r["id"])
        if sort == "step":
            out.sort(key=lambda r: r["sort_order"])
            out.sort(key=column, reverse=desc)
        elif sort:
            out.sort(key=key_of[sort], reverse=desc)
        elif scope == "done":
            out.sort(key=lambda r: r["updated_at"], reverse=True)
        else:
            out.sort(key=lambda r: r["sort_order"])
        return [r["id"] for r in out]

    def paged(body):
        ids, pages, page = [], [], 1
        while page <= 100:
            got = report("ListTasks", {**body, "page": page, "page_size": 4})
            pages.append(got)
            ids.extend(r["id"] for r in got.get("rows", []))
            if not got.get("has_more"):
                break
            page += 1
        return ids, pages
    done = lambda r: r["status"] == "Done"
    blocked_col = keys[column(next(r for r in rows if r["status"] == "Blocked"))]
    filters = [
        ("no filter", {}, lambda r: True),
        ("category", {"category": "bug"}, lambda r: r["category"] == "bug"),
        ("priority", {"priority": "High"}, lambda r: r["priority"] == "High"),
        ("estimated", {"estimated": "yes"}, lambda r: r["estimate"] > 0),
        ("unestimated", {"estimated": "no"}, lambda r: r["estimate"] <= 0),
        ("column", {"column": blocked_col}, lambda r: keys[column(r)] == blocked_col),
        ("project and column", {"project_id": project_id, "column": blocked_col},
         lambda r: r["project_id"] == project_id and keys[column(r)] == blocked_col),
        ("priority and column", {"priority": "Low", "column": blocked_col},
         lambda r: r["priority"] == "Low" and keys[column(r)] == blocked_col),
    ]
    cases = [("all", "", sort, desc, {}, lambda r: True) for sort in [""] + list(key_of) + ["step"]
             for desc in (False, True)]
    cases += [("all", name, sort, desc, body, keep) for name, body, keep in filters[1:]
              for sort, desc in (("title", False), ("step", True), ("due", True))]
    cases += [("done", name, sort, False, body, keep) for name, body, keep in filters[:3]
              for sort in ("", "priority", "step")]
    bad = []
    for scope, name, sort, desc, body, keep in cases:
        want = expected(lambda r: (scope == "all" or done(r)) and keep(r), sort, desc, scope)
        ids, pages = paged({"scope": scope, "sort": sort, "sort_dir": "desc" if desc else "asc", **body})
        whole = len(rows) if scope == "all" else sum(1 for r in rows if done(r))
        if ids != want or any(p.get("total") != len(want) or p.get("scope_total") != whole for p in pages):
            bad.append(f"{scope}/{name}/{sort or 'default'}/{'desc' if desc else 'asc'}: "
                       f"{len(ids)} vs {len(want)}, totals {[p.get('total') for p in pages][:2]}")
    check(f"store history: {len(cases)} sort and filter runs page exactly as a full sort", not bad, bad[:4])
    ids, pages = paged({"scope": "all", "q": "a", "priority": "High", "column": blocked_col, "sort": "title"})
    want = expected(lambda r: "a" in r["title"].lower() and r["priority"] == "High"
                    and keys[column(r)] == blocked_col, "title", False, "all")
    check("store history: a search with priority and column filters (loaded path) agrees", ids == want,
          f"{ids} vs {want}")
    empty = report("ListTasks", {"scope": "all", "column": "no-such-column", "page_size": 5})
    check("store history: an unknown column matches nothing", empty.get("total") == 0 and not empty.get("rows"),
          str(empty)[:200])


def sign_up(tag):
    # A second account for the tenant checks: its token, or "" on failure.
    name, password = f"ci-{tag}", f"Pw-{tag}-Xy7!"
    new_client()
    req("POST", "/__jac/auth/register", {"username": name, "password": password})
    _, _, raw = req("POST", "/__jac/auth/login", {"username": name, "password": password})
    return str(find_key(json.loads(raw) if raw else {}, "token") or "")


def filter_sets_suite(project_id, tag):
    # Saved filters: sets validate and keep only the board's keys, the board's
    # own filters round-trip through BoardSnapshot, a delete forgets the set
    # as the board's, and another account can reach none of it.
    global TOKEN

    def sets():
        return report("GetWorkspace").get("filter_sets", [])

    def board():
        b = report("BoardSnapshot", {"page_size": 1, "with_workspace": True})
        return b.get("board_filters"), b.get("board_set"), b.get("board_saved")

    check("filters: a fresh account has no sets and no board filters",
          sets() == [] and board() == ({}, "", False), f"{sets()} {board()}")
    for body, error in (({"name": "  ", "filters": {"priority": "High"}}, "invalid"),
                        ({"name": "Nothing", "filters": {"project": "all", "bogus": "x"}}, "empty"),
                        ({"name": "Person", "filters": {"assignee": "n:Member:1"}}, "empty"),
                        ({"name": "Elsewhere", "page": "log", "filters": {"priority": "High"}}, "invalid"),
                        ({"name": "Table", "page": "tasks", "filters": {"priority": "High"}}, "invalid")):
        got = report("SaveFilterSet", body)
        check(f"filters: SaveFilterSet refuses {body['name']!r} as {error}",
              got.get("ok") is False and got.get("error") == error, str(got))
    mine = report("SaveFilterSet", {"name": "  Mine  ", "filters": {
        "project": project_id, "priority": "High", "done": "hide", "tag": "All", "estimate": "maybe", "bogus": "x"}})
    mine_id = (mine.get("set") or {}).get("id", "")
    check("filters: a set keeps the board's keys set away from their default, trimmed name",
          mine.get("ok") and mine["set"].get("name") == "Mine" and mine["set"].get("page") == "board"
          and mine["set"].get("filters") == {"priority": "High", "done": "hide"}, str(mine))
    late = report("SaveFilterSet", {"name": "Late", "filters": {"due": "overdue"}})
    soon = report("SaveFilterSet", {"name": "Soon", "filters": {"due": "tomorrow", "priority": "Low"}})
    check("filters: a set keeps a Due value the board knows and drops one it does not",
          (late.get("set") or {}).get("filters") == {"due": "overdue"}
          and (soon.get("set") or {}).get("filters") == {"priority": "Low"}, f"{late} {soon}")
    for dated in (late, soon):
        report("DeleteFilterSet", {"set_id": (dated.get("set") or {}).get("id", "")})
    dup = report("SaveFilterSet", {"name": "MINE", "filters": {"priority": "Low"}})
    check("filters: a name is unique on its page ignoring case", dup.get("error") == "duplicate", str(dup))
    other = report("SaveFilterSet", {"name": "Z" * 80, "filters": {"role": "Architect"}})
    other_id = (other.get("set") or {}).get("id", "")
    check("filters: a long name is cut to 60 characters", other.get("ok") and len(other["set"]["name"]) == 60, str(other))
    clash = report("SaveFilterSet", {"set_id": other_id, "name": "mine", "filters": {"role": "Architect"}})
    check("filters: a rename cannot take another set's name", clash.get("error") == "duplicate", str(clash))
    renamed = report("SaveFilterSet", {"set_id": other_id, "name": "Design work", "filters": {"role": "Architect"}})
    check("filters: a set renames in place and keeps its role", renamed.get("ok") and renamed["set"].get("id") == other_id
          and renamed["set"].get("name") == "Design work"
          and renamed["set"].get("filters") == {"role": "Architect"}, str(renamed))
    check("filters: GetWorkspace lists the sets by name",
          [(s.get("name"), s.get("id")) for s in sets()] == [("Design work", other_id), ("Mine", mine_id)], str(sets()))
    kept = report("SetBoardFilters", {"filters": {"project": project_id, "priority": "Low", "junk": "1"}, "set_id": mine_id})
    check("filters: SetBoardFilters keeps the board's keys (not the project) and a set of this account",
          kept.get("filters") == {"priority": "Low"} and kept.get("set_id") == mine_id, str(kept))
    check("filters: BoardSnapshot carries the board's filters with the workspace",
          board() == ({"priority": "Low"}, mine_id, True), str(board()))
    poll = report("BoardSnapshot", {"page_size": 1})
    check("filters: the poll carries no filters", poll.get("board_saved") is False and poll.get("filter_sets") == [],
          str({k: poll.get(k) for k in ("board_saved", "filter_sets")}))
    gone = report("DeleteFilterSet", {"set_id": mine_id})
    check("filters: DeleteFilterSet deletes the set", gone.get("deleted") == mine_id, str(gone))
    check("filters: deleting the board's set forgets it and keeps the filters",
          board() == ({"priority": "Low"}, "", True)
          and [s.get("id") for s in sets()] == [other_id], f"{board()} {sets()}")
    again = report("DeleteFilterSet", {"set_id": mine_id})
    check("filters: a deleted set is not found", again.get("error") == "not_found", str(again))
    made = [report("SaveFilterSet", {"name": f"Set {i:02d}", "filters": {"priority": "High"}}) for i in range(49)]
    full = report("SaveFilterSet", {"name": "One too many", "filters": {"priority": "High"}})
    check("filters: a page holds 50 sets", all(m.get("ok") for m in made) and full.get("error") == "full",
          f"{sum(1 for m in made if m.get('ok'))} {full}")
    for m in made:
        report("DeleteFilterSet", {"set_id": (m.get("set") or {}).get("id", "")})

    home = TOKEN
    TOKEN = sign_up(f"{tag}b")
    if check("filters: a second account signs in", bool(TOKEN)):
        check("filters: another account sees none of the sets", sets() == [], str(sets()))
        for name, body in (("rename", {"set_id": other_id, "name": "Taken", "filters": {"priority": "High"}}),
                           ("delete", {"set_id": other_id})):
            got = report("SaveFilterSet" if name == "rename" else "DeleteFilterSet", body)
            check(f"filters: another account cannot {name} a set", got.get("error") == "not_found", str(got))
        took = report("SetBoardFilters", {"filters": {"priority": "High"}, "set_id": other_id})
        check("filters: another account cannot point its board at a set", took.get("set_id") == "", str(took))
    TOKEN = home
    check("filters: the set is untouched", [(s.get("id"), s.get("name")) for s in sets()] == [(other_id, "Design work")],
          str(sets()))


def fitted_weeks(spans):
    # The fit's rule (services/roadmap): whole weeks with a day to spare at
    # each end, four at least, grown towards today.
    today = date.today()
    first, last = (min(s[0] for s in spans), max(s[1] for s in spans)) if spans else (today, today)
    first, last = first - timedelta(days=1), last + timedelta(days=1)
    first, last = first - timedelta(days=first.weekday()), last + timedelta(days=6 - last.weekday())
    while (last - first).days < 27:
        if today < first:
            first -= timedelta(days=7)
        else:
            last += timedelta(days=7)
    return first.isoformat(), last.isoformat()


def roadmap_suite(tag):
    # A roadmap asked for no window is fitted to the project's dated work
    # (#79), on an account of its own so the other suites' totals stand.
    global TOKEN
    home = TOKEN
    TOKEN = sign_up(f"{tag}r")
    project = str(find_key(report("SaveProject", {"name": "Fitted"}), "id", "__jid") or "")
    today = date.today()

    def add(title, start, due, status="Backlog"):
        days = [d if isinstance(d, str) else (today + timedelta(days=d)).isoformat() for d in (start, due)]
        return report("CreateTask", {"title": title, "project_id": project, "status": status,
                                     "start_date": days[0], "due_date": days[1]})

    def road(**window):
        status, payload, reports = walker("RoadmapSnapshot", {"project_id": project, **window})
        return reports[0] if reports else {"status": status, "payload": str(payload)[:200]}

    def fits(label, spans, rows, outside):
        got = road()
        want = (*fitted_weeks([(today + timedelta(days=a), today + timedelta(days=b)) for a, b in spans]), rows, outside)
        seen = (got.get("from_date"), got.get("to_date"), len(got.get("rows", [])), got.get("outside"))
        check(f"roadmap: {label}", seen == want, f"{seen} vs {want} {got.get('payload', '')}")

    fits("with nothing dated it opens on four weeks from this one", [], 0, 0)
    add("Shipped", -3, -2, "Done")
    fits("with no open work it is fitted to what was just done", [(-3, -2)], 1, 0)
    add("Overdue", -40, -35)
    fits("late work alone is fitted, not called unscheduled", [(-40, -35)], 1, 0)
    add("Ahead", 10, 20)
    fits("it runs from the first open task to the last", [(-40, 20)], 3, 0)
    add("Forgotten", -420, -415)
    fits("a ticket from last year does not stretch it, and is counted", [(-40, 20)], 3, 1)
    add("Never", "9999-12-31", "9999-12-31")
    fits("nor does a date out of any calendar", [(-40, 20)], 3, 2)
    asked = {"from_date": (today - timedelta(days=430)).isoformat(), "to_date": (today - timedelta(days=400)).isoformat()}
    got = road(**asked)
    check("roadmap: a window that is asked for is answered as asked",
          {k: got.get(k) for k in asked} == asked and [r.get("title") for r in got.get("rows", [])] == ["Forgotten"]
          and got.get("outside") == 3, str(got)[:300])
    TOKEN = home


def ai_suite(task_id, tag):
    # Agents start only with a key (#222), a workspace with no runs lists none,
    # the review walkers #195 retired and the switches #222 retired are not
    # served, and each role that owns a step has an agent of its own.
    global TOKEN

    def settings():
        return report("GetAiSettings")

    fresh = settings()
    check("ai: a fresh workspace's agents have not started", fresh.get("enabled") is False
          and fresh.get("enabled_at") == "", str(fresh))
    none = report("StartAgents")
    check("ai: StartAgents without a key starts nothing", none.get("error") == "no_key" and settings() == fresh, str(none))
    check("ai: a task with no runs lists none", report("ListRuns", {"task_id": task_id}) == [], "")
    activity = report("ListAgentRuns")
    check("ai: a workspace with no runs has an empty activity page and the daily limit",
          activity.get("rows") == [] and activity.get("has_more") is False and activity.get("daily_limit", 0) > 0,
          str(activity))
    row = report("GetTask", {"task_id": task_id})
    check("ai: a task carries no review outcome any more", row.get("ai_state") == ""
          and not any(k in row for k in ("ai_outcome", "ai_comments", "ai_blocking")), str(sorted(row))[:300])
    check("ai: GetWorkspace counts no open runs", report("GetWorkspace").get("ai_open") == 0, "")
    for name in ("RetryRun", "CancelRun"):
        for what, rid in (("a malformed id", "not-a-jid"), ("a task id", task_id)):
            got = report(name, {"run_id": rid})
            check(f"ai: {name} on {what} is not found", got.get("error") == "not_found", str(got))
    for name in ("ListResponsibilities", "SaveResponsibility", "DeleteResponsibility", "CheckReviewService",
                 "SetAiEnabled"):
        status, payload, reports = req_walker_at("services.agents.agents", name)
        check(f"ai: {name} is no longer served", status == 404 and not reports, f"{status} {str(payload)[:200]}")
    for name in ("DeleteAgent", "SetAgentEnabled"):
        status, payload, reports = req_walker_at("services.agents.crew", name)
        check(f"ai: {name} is no longer served", status == 404 and not reports, f"{status} {str(payload)[:200]}")

    # Each role that owns a step has its own agent, and an edit cannot
    # make one or move it to another role or step (#196).
    agents = report("ListAgents", {"today": date.today().isoformat()}) or []
    steps = report("GetFlowLine", {"with_counts": False}) or []
    owners = sorted({s.get("owner") for s in steps if s.get("owner") and s.get("owner") != "anyone"})
    check("ai: the seeded workspace has one agent for each role that owns a step, and none has a switch",
          sorted(a.get("name") for a in agents) == owners and all(
              a.get("for_role") is True and "enabled" not in a and a.get("duties") == ["implement"]
              for a in agents), str(agents)[:300])
    check("ai: a second read makes no more", len(report("ListAgents") or []) == len(agents), "")
    roles = report("GetWorkspace").get("roles", [])
    check("ai: GetWorkspace names each owning role's agent",
          sorted(a.get("id") for a in agents) == sorted(r.get("agent_id") for r in roles if r.get("agent_id"))
          and not any(r.get("agent_on") for r in roles), str([(r.get("name"), r.get("agent_id")) for r in roles]))
    first = agents[0] if agents else {}
    keep = {"agent_id": first.get("id", ""), "role_id": first.get("role_id", ""), "steps": first.get("steps", []),
            "duties": first.get("duties", []), "prompt": "Brief.", "rules": "", "model": first.get("model", ""),
            "commands": [], "repo_id": ""}
    refused = [report("SaveAgent", {**keep, "agent_id": ""}).get("error"),
               report("SaveAgent", {**keep, "role_id": "x"}).get("error"),
               report("SaveAgent", {**keep, "steps": []}).get("error")]
    check("ai: SaveAgent makes no agent and keeps the role and steps",
          refused == ["not_found", "fixed_by_role", "fixed_by_role"], str(refused))
    saved = report("SaveAgent", keep).get("agent") or {}
    check("ai: SaveAgent edits the brief", saved.get("prompt") == "Brief." and saved.get("name") == first.get("name"),
          str(saved)[:300])

    home = TOKEN
    TOKEN = sign_up(f"{tag}ai")
    if check("ai: a second account signs in", bool(TOKEN)):
        report("SaveProviderKey", {"provider": "anthropic", "api_key": "sk-ant-gate-ABCDEF0123456789"})
        theirs = report("ListAiKeys").get("providers") or [{}]
        check("ai: another account's key is its own", theirs[0].get("connected") is True, str(theirs))
        check("ai: another account cannot list a task's runs", report("ListRuns", {"task_id": task_id}) == [], "")
        check("ai: another account's activity page is its own", report("ListAgentRuns").get("rows") == [], "")
        theirs = report("ListAgents") or []
        check("ai: another account sees none of the first's agents",
              not {x.get("id") for x in theirs} & {x.get("id") for x in agents}, str(theirs)[:200])
        got = report("SaveAgent", keep)
        check("ai: and cannot edit one", got.get("error") == "not_found", str(got))
    TOKEN = home
    mine = report("ListAiKeys").get("providers") or [{}]
    check("ai: the first account still has no key and no start", mine[0].get("connected") is False
          and settings().get("enabled") is False, str(mine))


def req_walker_at(module, name):
    # A walker at a path the server may no longer declare: what was served
    # there before is asked for by its old module.
    status, _, raw = req("POST", f"/__jac/spawn/{SPACE}/{module}/{name}", {"fields": {}})
    try:
        payload = json.loads(raw)
    except ValueError:
        payload = {"raw": raw[:300].decode(errors="replace")}
    data = payload.get("data") if isinstance(payload, dict) else None
    reports = data.get("reports") if isinstance(data, dict) else None
    return status, payload, reports or []


def chat_suite(project_id):
    # #197: this server has no sandbox host, so a chat is refused before
    # anything is stored, and an id that is not the caller's chat is unknown.
    # acp_gate.py drives whole chats on a server with one.
    empty = report("StartChat", {"text": "   ", "project_id": project_id})
    check("chat: an empty message is refused", empty.get("error") == "empty", str(empty))
    long = report("StartChat", {"text": "x" * 4001, "project_id": project_id})
    check("chat: a message over 4000 characters is refused", long.get("error") == "too_long", str(long))
    none = report("StartChat", {"text": "What is stuck?", "project_id": project_id})
    check("chat: a server with no sandbox host has no chat", none.get("error") == "no_sandbox"
          and "chat" not in none, str(none))
    check("chat: and nothing was stored", report("ListChats") == [], str(report("ListChats")))
    for name in ("SendChat", "StopChat", "ListChatEvents"):
        for what, cid in (("a malformed id", "not-a-jid"),
                          ("an unknown id", "n:ChatSession:00000000-0000-4000-8000-000000000000"),
                          ("a project's id", project_id)):
            got = report(name, {"chat_id": cid, **({"text": "Hi"} if name == "SendChat" else {})})
            check(f"chat: {name} on {what} is not found", got.get("error") == "not_found", str(got))


def role_names_suite(tag):
    # #18, #36, #193, #194: the roles are the four the seed makes, nothing
    # adds, renames or deletes one, and a move names the role that owns the
    # step it lands on, where it used to hand the task to a person.
    global TOKEN
    home = TOKEN
    TOKEN = sign_up(f"{tag}r")
    if not check("roles: an account of their own signs in", bool(TOKEN)):
        TOKEN = home
        return

    def names():
        return [r.get("name") for r in report("ListRoles") or []]

    report("SeedWorkspace")
    seeded = sorted(names())
    check("roles: the seed makes Flowline's four roles", seeded == sorted(
        ["Product Engineer", "Model Pilot Engineer", "Architect", "Model Oversight Engineer"]), str(seeded))
    project = report("SaveProject", {"name": "Roles"}).get("__jid", "")
    steps = {s.get("name"): s.get("id") for s in report("GetFlowLine", {"with_counts": False}) or []}
    made = report("CreateTask", {"title": "Handed on", "project_id": project, "step_id": steps.get("Incoming", ""),
                                 "due_date": date.today().isoformat()})
    landed = report("MoveTask", {"task_id": made.get("id", ""), "step_id": steps.get("Ready", "")})
    today = date.today()
    lines = [r.get("activity") for r in report("ListLogEntries", {
        "task_id": made.get("id", ""), "from_date": (today - timedelta(days=1)).isoformat(),
        "to_date": (today + timedelta(days=1)).isoformat()}).get("rows", [])]
    check("roles: a move onto a step names the role that owns it, and the task holds no person",
          "Moved to Ready · Product Engineer" in lines and "assignee_names" not in landed
          and "assignee_ids" not in landed, f"{lines} {sorted(landed)}"[:300])
    back = report("MoveTask", {"task_id": made.get("id", ""), "step_id": steps.get("Incoming", "")})
    lines = [r.get("activity") for r in report("ListLogEntries", {
        "task_id": made.get("id", ""), "from_date": (today - timedelta(days=1)).isoformat(),
        "to_date": (today + timedelta(days=1)).isoformat()}).get("rows", [])]
    check("roles: a step anyone may take names no role", back.get("step_id") == steps.get("Incoming")
          and "Moved to Incoming" in lines, str(lines)[:300])

    for name, body in (("SaveRole", {"name": "Reviewer"}),
                       ("SaveRole", {"name": "Architect", "new_name": "Designer"}),
                       ("DeleteRole", {"name": "Architect"})):
        status, _, _ = req("POST", f"/__jac/spawn/{SPACE}/services.roster.roster/{name}", {"fields": body})
        check(f"roles: {name} is no longer served", status != 200, str(status))
    check("roles: nothing changed them", sorted(names()) == seeded, str(names()))
    TOKEN = home


def wait_ready():
    deadline = time.time() + READY_TIMEOUT
    while time.time() < deadline:
        try:
            status, _, _ = req("GET", "/__jac/auth/")
            if status == 200:
                return True
        except (urllib.error.URLError, OSError):
            pass
        time.sleep(3)
    return False


def main() -> int:
    global TOKEN
    if not check("server ready within timeout", wait_ready()):
        return 2

    module = ENDPOINTS.get("ListProjects", "unknown")
    status, _, _ = req("POST", f"/__jac/spawn/{SPACE}/{module}/ListProjects", {"fields": {}})
    check("anonymous walker call is 401", status == 401, str(status))
    status, _, _ = req("GET", "/__jac/auth/me")
    check("anonymous /__jac/auth/me is 401", status == 401, str(status))

    tag = uuid.uuid4().hex[:10]
    name = f"ci-{tag}"
    new_client()
    password = f"Pw-{tag}-Xy7!"
    status, _, raw = req("POST", "/__jac/auth/register", {"username": name, "password": password})
    check("register", status in (200, 201), f"{status} {raw[:200]!r}")
    status, _, raw = req("POST", "/__jac/auth/login", {"username": name, "password": password})
    payload = json.loads(raw) if raw else {}
    TOKEN = str(find_key(payload, "token") or "")
    if not check("login returns a token", status == 200 and bool(TOKEN), f"{status} {raw[:200]!r}"):
        return 1
    status, _, raw = req("GET", "/__jac/auth/me")
    check("/__jac/auth/me names the caller", status == 200 and name.encode() in raw, f"{status} {raw[:200]!r}")

    status, payload, reports = walker("ListProjects")
    rows = reports[0] if reports and isinstance(reports[0], list) else reports
    check("ListProjects on a fresh account is empty", status == 200 and rows == [], f"{status} {payload}")

    # The accounts plugin keeps no profile, so the workspace's name is the app's.
    check("GetOrganization on a fresh account has no name", report("GetOrganization").get("name") == "")
    saved = report("SaveOrganization", {"name": "  CI Org  "})
    check("SaveOrganization trims the name and GetOrganization reads it back",
          saved.get("name") == "CI Org" and report("GetOrganization").get("name") == "CI Org", str(saved))
    cut = report("SaveOrganization", {"name": "x" * 200})
    check("SaveOrganization cuts a name at 120 characters", len(cut.get("name", "")) == 120, str(len(cut.get("name", ""))))
    report("SaveOrganization", {"name": "CI Org"})

    status, payload, reports = walker("SaveProject", {"name": "CI Project", "description": "smoke"})
    project = reports[0] if reports else {}
    project_id = str(find_key(project, "id", "__jid") or "")
    check("SaveProject reports the project", status == 200 and bool(project_id), f"{status} {payload}")

    status, payload, reports = walker("ListProjects")
    rows = reports[0] if reports and isinstance(reports[0], list) else reports
    check("ListProjects now lists it", status == 200 and len(rows) == 1
          and rows[0].get("name") == "CI Project", f"{status} {payload}")

    status, payload, reports = walker("CreateTask", {
        "title": f"CI task {tag}", "priority": "High", "project_id": project_id,
    })
    task = reports[0] if reports else {}
    task_id = str(find_key(task, "id", "__jid") or "")
    check("CreateTask reports the task", status == 200 and bool(task_id)
          and task.get("title") == f"CI task {tag}", f"{status} {payload}")

    status, payload, reports = walker("CreateTask", {"title": "no project", "priority": "High"})
    check("CreateTask without a project creates nothing", status == 200 and not reports, f"{status} {payload}")

    status, payload, reports = walker("ListTasks", {"scope": "working"})
    page = reports[0] if reports else {}
    titles = [r.get("title") for r in page.get("rows", [])]
    check("ListTasks pages the new task", status == 200 and page.get("total") == 1
          and titles == [f"CI task {tag}"], f"{status} {payload}")

    # #227: a list row is slim. The note's first line and the checklist counts
    # ride instead of the notes and the items, which GetTask carries.
    status, payload, reports = walker("UpdateTask", {
        "task_id": task_id, "title": f"CI task {tag}", "category": "", "tags": [], "estimate": 0, "priority": "High",
        "status": "Backlog", "step_id": "", "due_date": "", "start_date": "",
        "notes": "First line of the notes.\nSecond line.", "issue_link": "", "pr_link": "",
        "review_due": "", "project_id": project_id})
    check("UpdateTask reports the notes", status == 200 and bool(reports)
          and str(reports[0].get("notes", "")).startswith("First line"), f"{status} {payload}")
    status, payload, reports = walker("AddChecklistItem", {"task_id": task_id, "text": "one step"})
    check("AddChecklistItem reports the checklist", status == 200 and bool(reports)
          and len(reports[0].get("checklist", [])) == 1, f"{status} {payload}")
    row = report("ListTasks", {"scope": "working"}).get("rows", [{}])[0]
    check("ListTasks rows carry note_lead and the checklist counts, no notes or items",
          "notes" not in row and "checklist" not in row and "gh_assignees" not in row
          and row.get("note_lead") == "First line of the notes." and row.get("checklist_total") == 1
          and row.get("checklist_done") == 0, str(row)[:300])
    full = report("GetTask", {"task_id": task_id})
    check("GetTask carries the notes and the checklist for the task sheet",
          str(full.get("notes", "")).startswith("First line") and len(full.get("checklist", [])) == 1
          and full.get("note_lead") == "First line of the notes." and full.get("checklist_total") == 1
          and full.get("gh_assignees") == [], str(full)[:300])

    # #194: no walker reads or writes a person any more.
    for module, name in (("services.roster.roster", "SaveMember"), ("services.roster.roster", "ListMembers"),
                         ("services.roster.roster", "ArchiveMember"), ("services.roster.roster", "SetMemberRoles"),
                         ("services.projects.projects", "AssignToProject"),
                         ("services.projects.projects", "UnassignFromProject")):
        status, _, _ = req("POST", f"/__jac/spawn/{SPACE}/{module}/{name}", {"fields": {}})
        check(f"{name} is no longer served", status != 200, str(status))
    # #197: Ask and what only Ask read are gone; the chat is the one way to ask.
    for module, name in (("services.assistant.assistant", "AskOrPropose"),
                         ("services.assistant.assistant", "WriteStandup"),
                         ("services.insights.insights", "Digest"),
                         ("services.tasks.tasks", "ListTaskTitles")):
        status, _, _ = req("POST", f"/__jac/spawn/{SPACE}/{module}/{name}", {"fields": {}})
        check(f"{name} is no longer served", status != 200, str(status))

    status, payload, reports = walker("ListTasks", {"scope": "working", "project_id": project_id})
    page = reports[0] if reports else {}
    check("ListTasks project filter keeps it", status == 200 and page.get("total") == 1, f"{status} {payload}")

    status, payload, reports = walker("TaskCounts")
    check("TaskCounts answers", status == 200 and bool(reports), f"{status} {payload}")
    status, payload, reports = walker("GetFlowLineMeta")
    check("GetFlowLineMeta answers", status == 200 and bool(reports), f"{status} {payload}")

    # The one read the pages open with: the lists BoardSnapshot carries, the
    # flow line's record and the GitHub connection view, in one call.
    status, payload, reports = walker("GetWorkspace")
    ws = reports[0] if reports and isinstance(reports[0], dict) else {}
    lists = ("projects", "steps", "repos", "roles", "filter_sets")
    check("GetWorkspace reports the workspace lists, and no members",
          status == 200 and all(isinstance(ws.get(k), list) for k in lists) and "members" not in ws
          and isinstance(ws.get("github"), dict) and "flow_name" in ws, f"{status} {payload}")
    counts = {}
    for name in ("ListProjects", "ListRoles"):
        _, _, rows = walker(name)
        counts[name] = len(rows[0]) if rows and isinstance(rows[0], list) else -1
    check("GetWorkspace counts match the list walkers",
          len(ws.get("projects", [])) == counts["ListProjects"] == 1
          and len(ws.get("roles", [])) == counts["ListRoles"],
          f"{ {k: len(ws.get(k, [])) for k in lists} } vs {counts}")

    parity_suite(project_id, tag)
    log_paging_suite(project_id, tag)
    log_counts_suite(project_id, tag)
    history_pages_suite(project_id)
    history_store_suite(project_id)
    filter_sets_suite(project_id, tag)
    roadmap_suite(tag)
    ai_suite(task_id, tag)
    role_names_suite(tag)
    chat_suite(project_id)

    with ThreadPoolExecutor(max_workers=8) as pool:
        codes = list(pool.map(lambda _: walker("ListTasks", {"scope": "working"})[0], range(16)))
    check("16 concurrent ListTasks all succeed", all(c == 200 for c in codes), str(codes))

    print("api gate: " + ("PASS" if not FAILS else f"FAIL ({len(FAILS)})"))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
