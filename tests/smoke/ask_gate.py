#!/usr/bin/env python3
"""Smoke test for Ask's server route (AskOrPropose) against a running server
whose JAC_LLM_ADDRESS points at model_stub.py. The gate scripts what the
model says and asserts what the server does with it: a question is answered
from the snapshot, an instruction becomes a proposal whose every name is one
the board has, a change that cannot be proposed gets a plain sentence and
never a snapshot answer, and one workspace's board never reaches another's
model call. It says nothing about how well a real model reads a message.
Reuses webhook_gate's helpers. Usage: ask_gate.py [base_url] [model_stub_url]"""
import json
import sys

import webhook_gate as wg
from webhook_gate import check, walker

MODEL = (sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:8098").rstrip("/")
STEPS = ["Incoming", "Ready", "Building", "Design", "In review", "Final check", "Done"]
KIND_STATUS = {"start": "Backlog", "active": "In Progress", "handoff": "Review",
               "blocked": "Blocked", "done": "Done"}
# A Tuesday, so the Friday the issue's sentence names is the 18th.
TODAY, FRIDAY = "2026-12-15", "2026-12-18"
ADD = {"add_task": True, "move_task": False}
MOVE = {"add_task": False, "move_task": True}
NEITHER = {"add_task": False, "move_task": False}
ISSUE_29 = "Add a task for Sam Ortiz to add backoff to the coupon lookup, due Friday."
ISSUE_30 = "Move 'Tax calculation for EU orders' to Done"
SNAPSHOT_RULES = "Answer ONLY from the workspace snapshot"


def script(*answers):
    """Queue what the model's next calls say, and forget the calls so far."""
    return wg.req(MODEL, "POST", "/_stub/script", {"answers": list(answers)}, auth=False)[0]


def calls():
    status, raw = wg.req(MODEL, "GET", "/_stub/calls", auth=False)
    return json.loads(raw).get("calls", []) if status == 200 else []


def args_of(call):
    """The arguments one model call carried."""
    for m in call.get("messages") or []:
        if m.get("role") == "user":
            try:
                return json.loads(m.get("content") or "{}")
            except (TypeError, ValueError):
                return {}
    return {}


def rules_of(call):
    return " ".join(str(m.get("content") or "") for m in call.get("messages") or [] if m.get("role") == "system")


def ask(message, answers, **fields):
    """One message to AskOrPropose with the model's answers scripted: the
    reply (None when the walker reports nothing) and the model calls made."""
    script(*answers)
    body = {"message": message, "from_date": "2026-12-09", "to_date": TODAY}
    body.update(fields)
    status, reports, raw = wg.spawn("AskOrPropose", body)
    reply = reports[0] if reports and isinstance(reports[0], dict) else None
    if status != 200:
        reply = {"_status": status, "_raw": raw[:300].decode(errors="replace")}
    return reply, calls()


def task_draft(**said):
    draft = {"title": "", "project": "", "assignee": "", "step": "", "priority": "", "category": "",
             "due_date": "", "note": "", "confidence": "high"}
    draft.update(said)
    return draft


def move_draft(task, step, **said):
    draft = {"task": task, "step": step, "note": "", "confidence": "high"}
    draft.update(said)
    return draft


def proposal_of(reply):
    return (reply or {}).get("proposal") or {}


def sentence(name, reply, made, wanted):
    """A change that cannot be proposed: one plain sentence, after exactly
    the router's call and the draft's, so the snapshot answer never ran."""
    text = (reply or {}).get("text") or ""
    check(name, (reply or {}).get("kind") == "answer" and not proposal_of(reply)
          and all(w in text for w in wanted) and len(made) == 2, (reply, len(made)))


def seed():
    walker("ApplyTemplate", {"template_key": "jaseci"})
    first = walker("SaveProject", {"name": "Checkout"})
    second = walker("SaveProject", {"name": "Mobile app"})
    pid, scope = first.get("__jid") or first.get("id") or "", second.get("__jid") or second.get("id") or ""
    steps = (wg.spawn("GetFlowLine", {"project_id": pid})[1] or [[]])[0]
    by = {s["name"]: s for s in steps}
    check("the workspace has the template's seven steps", [s["name"] for s in steps] == STEPS, steps)
    people = {}
    for name, last in (("Sam", "Ortiz"), ("Maya", "Chen"), ("Dana", "Kim")):
        people[name] = walker("SaveMember", {"first_name": name, "last_name": last, "roles": ["Developer"]}).get("id", "")
    tasks = {}
    for title, step, extra in (
            ("Tax calculation for EU orders", "Final check", {"category": "Payments"}),
            ("Retry failed card payments", "Building", {"due_date": "2026-12-20"}),
            ("Coupon field loses focus on error", "Incoming", {}),
            ("Coupon lookup times out", "Incoming", {})):
        made = walker("CreateTask", {"title": title, "project_id": pid, "step_id": by[step]["id"],
                                     "assignee_ids": [people["Maya"]], **extra})
        tasks[title] = made.get("id", "")
    check("the workspace is seeded", bool(pid and scope and all(people.values()) and all(tasks.values())),
          (pid, scope, people, tasks))
    return scope, by, people, tasks


def question_suite():
    reply, made = ask("How many tasks are on Incoming?", [NEITHER, "Two tasks are on Incoming."])
    check("a question is answered",
          (reply or {}).get("kind") == "answer" and (reply or {}).get("text") == "Two tasks are on Incoming."
          and not proposal_of(reply), reply)
    check("  after the router's call and one answer", len(made) == 2, len(made))
    if len(made) == 2:
        check("  and the answer reads the workspace snapshot",
              "workspace" in args_of(made[1]) and SNAPSHOT_RULES in rules_of(made[1]), list(args_of(made[1])))
    script()
    status, reports, _ = wg.spawn("AskOrPropose", {"message": "   "})
    check("an empty message reports nothing and asks no model", status == 200 and not reports and not calls(),
          (status, reports))


def create_suite(scope, by, people):
    reply, made = ask(ISSUE_29, [ADD, task_draft(
        title="Add backoff to the coupon lookup", assignee="sam ortiz", due_date=FRIDAY,
        note="Adds a task for Sam Ortiz, due Friday.", confidence="High")], project_id=scope)
    p = proposal_of(reply)
    check("the issue's sentence becomes a proposal to add a task",
          (reply or {}).get("kind") == "change" and p.get("kind") == "create_task"
          and p.get("title") == "Add backoff to the coupon lookup", reply)
    check("  with the person as the roster spells them", p.get("assignee") == "Sam Ortiz", p.get("assignee"))
    check("  due on the Friday the calendar names", p.get("due_date") == FRIDAY, p.get("due_date"))
    check("  on the first start step, by name and id",
          p.get("step") == "Incoming" and p.get("step_id") == by["Incoming"]["id"] and p.get("status") == "Backlog",
          (p.get("step"), p.get("step_id"), p.get("status")))
    check("  in the project the page is on", p.get("project") == "Mobile app", p.get("project"))
    check("  with its confidence normalised and no task named", p.get("confidence") == "high" and p.get("task_id") == "",
          (p.get("confidence"), p.get("task_id")))
    check("  after two model calls", len(made) == 2, len(made))
    if len(made) == 2:
        board = args_of(made[1]).get("board") or {}
        check("  the draft is given today and the days ahead",
              board.get("today") == TODAY and {"date": FRIDAY, "weekday": "Friday"} in (board.get("days") or []),
              (board.get("today"), board.get("days")))
        check("  the steps, the projects with the page's first, and the people",
              board.get("steps") == STEPS and board.get("projects") == ["Mobile app", "Checkout"]
              and sorted(board.get("people") or []) == ["Dana Kim", "Maya Chen", "Sam Ortiz"], board)
        check("  the categories in use and no task list",
              board.get("categories") == ["Payments"] and board.get("tasks") == [], board)
        check("  and neither call runs under the snapshot's rules or carries the snapshot",
              all(SNAPSHOT_RULES not in rules_of(c) and "workspace" not in args_of(c) for c in made))
    made_task = walker("CreateTask", {"title": p.get("title", ""), "project_id": scope, "step_id": p.get("step_id", ""),
                                      "status": p.get("status", ""), "due_date": p.get("due_date", ""),
                                      "assignee_ids": [people["Sam"]]})
    check("  and CreateTask lands it on that step",
          made_task.get("step_id") == by["Incoming"]["id"] and made_task.get("due_date") == FRIDAY, made_task)

    reply, made = ask("Add a task for Alex to wire the billing page", [ADD, task_draft(
        title="Wire the billing page", project="Billing", assignee="Alex Stone", step="Staging",
        priority="Urgent", category="Platform", due_date="next Friday", confidence="certain")])
    p = proposal_of(reply)
    check("a name the board does not have is dropped, never passed on",
          p.get("kind") == "create_task" and p.get("assignee") == "" and p.get("priority") == ""
          and p.get("category") == "" and p.get("due_date") == "" and p.get("confidence") == "", p)
    check("  an unknown project falls to the default, an unknown step to the start",
          p.get("project") == "Checkout" and p.get("step") == "Incoming" and p.get("step_id") == by["Incoming"]["id"], p)

    reply, made = ask("Add a high priority task for Maya to design the receipt, starting in Building",
                      [ADD, task_draft(title="Design the receipt", project="mobile app", assignee="Maya",
                                       step="building", priority="high", category="payments")])
    p = proposal_of(reply)
    check("a name is matched whatever its case, a person by one name",
          p.get("project") == "Mobile app" and p.get("assignee") == "Maya Chen" and p.get("priority") == "High"
          and p.get("category") == "Payments", p)
    check("  a named step is where the task starts",
          p.get("step") == "Building" and p.get("step_id") == by["Building"]["id"]
          and p.get("status") == KIND_STATUS[by["Building"]["kind"]], p)

    reply, made = ask("Add a task to price the bundles, in Ready", [ADD, task_draft(title="Price the bundles", step="Ready")])
    sentence("a step's entry rule refuses a new task in a sentence", reply, made, ["Price the bundles", "Ready needs a due date"])
    reply, made = ask("Add a task to price the bundles, in Ready, due Friday",
                      [ADD, task_draft(title="Price the bundles", step="Ready", due_date=FRIDAY)])
    p = proposal_of(reply)
    check("  and lets it through once the rule is met",
          p.get("step") == "Ready" and p.get("step_id") == by["Ready"]["id"] and p.get("due_date") == FRIDAY, reply)

    reply, made = ask("Add a task", [ADD, task_draft(title="  ")])
    sentence("a new task with no title asks what the task is", reply, made, ["Say what the task is"])


def move_suite(by, tasks):
    tax = "Tax calculation for EU orders"
    reply, made = ask(ISSUE_30, [MOVE, move_draft("tax calculation for eu orders", "done", note="Moves it to Done.")])
    p = proposal_of(reply)
    check("a move becomes a proposal naming the task by id",
          (reply or {}).get("kind") == "change" and p.get("kind") == "move_task" and p.get("title") == tax
          and p.get("task_id") == tasks[tax], reply)
    check("  and the step by name, id and status",
          p.get("step") == "Done" and p.get("step_id") == by["Done"]["id"] and p.get("status") == "Done"
          and p.get("project") == "Checkout", p)
    check("  after two model calls", len(made) == 2, len(made))
    if len(made) == 2:
        board = args_of(made[1]).get("board") or {}
        check("  the draft is given the steps and each task with the step it is on",
              board.get("steps") == STEPS
              and {"title": tax, "step": "Final check", "project": "Checkout"} in (board.get("tasks") or []), board)
        check("  and neither call runs under the snapshot's rules",
              all(SNAPSHOT_RULES not in rules_of(c) and "workspace" not in args_of(c) for c in made))
    moved = walker("MoveTask", {"task_id": p.get("task_id", ""), "step_id": p.get("step_id", ""),
                                "status": p.get("status", "")})
    check("  and MoveTask lands it there", moved.get("step_id") == by["Done"]["id"] and not moved.get("refused"), moved)

    reply, made = ask("Move the moon base to Done", [MOVE, move_draft("Ship the moon base", "Done")])
    sentence("a task the board does not have is said so", reply, made, ["No task on the board is called", "Ship the moon base"])
    reply, made = ask("Move it to Done", [MOVE, move_draft("", "Done")])
    sentence("a move that names no task asks which", reply, made, ["Say which task to move"])
    reply, made = ask("Move the coupon task to Building", [MOVE, move_draft("coupon", "Building")])
    sentence("several matching tasks are listed", reply, made,
             ["More than one task matches", "Coupon field loses focus on error", "Coupon lookup times out"])
    reply, made = ask("Move the retry task to Staging", [MOVE, move_draft("Retry failed card payments", "Staging")])
    sentence("an unknown step lists the steps", reply, made, ["Say which step", ", ".join(STEPS)])
    reply, made = ask("Move the retry task to Building", [MOVE, move_draft("Retry failed card payments", "Building")])
    sentence("a task already on the step is said so", reply, made, ["Retry failed card payments", "is already on Building"])
    reply, made = ask("Move the coupon field task to Ready", [MOVE, move_draft("Coupon field loses focus on error", "Ready")])
    sentence("a step's entry rule refuses a move in a sentence", reply, made,
             ["Coupon field loses focus on error", "Ready needs a due date"])
    reply, made = ask("Move the retry task to review", [MOVE, move_draft("Retry failed card payments", "review")])
    sentence("  and so does the linked PR rule, the step named by one word", reply, made, ["In review needs a linked PR"])


def failure_suite():
    reply, made = ask(ISSUE_29, [])
    check("a model that is down reports nothing", reply is None and len(made) >= 1, (reply, len(made)))
    reply, made = ask(ISSUE_29, [ADD])
    check("a draft that fails reports nothing, and no snapshot answer stands in",
          reply is None and all(SNAPSHOT_RULES not in rules_of(c) for c in made), (reply, len(made)))


def propose_action_suite(by, tasks):
    script(MOVE, move_draft("Retry failed card payments", "Design"))
    p = walker("ProposeAction", {"instruction": "Move the retry task to Design", "to_date": TODAY})
    check("ProposeAction reports the same proposal",
          p.get("kind") == "move_task" and p.get("task_id") == tasks["Retry failed card payments"]
          and p.get("step_id") == by["Design"]["id"], p)
    script(NEITHER)
    p = walker("ProposeAction", {"instruction": "What is blocked?", "to_date": TODAY})
    check("  and kind none for a message that asks for no change", p.get("kind") == "none" and bool(p.get("note")), p)


def boards(made):
    """Every board the model was handed in these calls, as one text."""
    return json.dumps([args_of(c).get("board") for c in made])


def isolation_suite(a_scope):
    """A second workspace, with no flow line of its own: the first's board is
    in none of its model calls, and none of the first's names resolve here."""
    wg.login("ask-b")
    reply, made = ask("Add a task to draft the plan", [ADD, task_draft(title="Draft the plan")], project_id=a_scope)
    sentence("a workspace with no project is told to make one", reply, made, ["Create a project first"])
    walker("SaveProject", {"name": "Field notes"})
    reply, made = ask(ISSUE_29, [ADD, task_draft(title="Add backoff", project="Checkout", assignee="Sam Ortiz",
                                                 step="Final check", category="Payments")], project_id=a_scope)
    p, sent = proposal_of(reply), boards(made)
    check("another workspace's board is in no model call",
          len(made) == 2 and "Field notes" in sent
          and all(w not in sent for w in ("Sam Ortiz", "Checkout", "Mobile app", "Final check", "Payments")), sent[:300])
    check("  and its names resolve to nothing here",
          p.get("kind") == "create_task" and p.get("project") == "Field notes" and p.get("assignee") == ""
          and p.get("category") == "" and p.get("step") == "" and p.get("step_id") == "", p)
    reply, made = ask(ISSUE_30, [MOVE, move_draft("Tax calculation for EU orders", "Done")])
    sentence("  and its task cannot be found for a move", reply, made, ["No task on the board is called"])
    check("  nor is it in the move's model call", "Tax calculation" not in boards(made), boards(made)[:300])


def main() -> int:
    if not check("server ready within timeout", wg.wait_ready()):
        return 2
    if not check("model stub reachable", script() == 200):
        return 2
    wg.login("ask-a")
    scope, by, people, tasks = seed()
    question_suite()
    create_suite(scope, by, people)
    move_suite(by, tasks)
    failure_suite()
    propose_action_suite(by, tasks)
    isolation_suite(scope)
    script()
    print(f"\n{len(wg.FAILS)} failed" if wg.FAILS else "\nall Ask checks passed")
    return 1 if wg.FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
