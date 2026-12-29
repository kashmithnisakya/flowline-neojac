impl described(spec: dict[str, any], about: str) -> dict[str, any] {
    out = dict(spec);
    out["description"] = about;
    return out;
}

impl schema_of(props: dict[str, any], required: list[str]) -> dict[str, any] {
    return {
        "type": "object",
        "properties": props,
        "required": required,
        "additionalProperties": False,
    };
}

impl tool_list -> list[dict[str, any]] {
    ident: dict[str, any] = {"type": "string", "maxLength": 64};
    line: dict[str, any] = {"type": "string", "maxLength": 200};
    day: dict[str, any] = {"type": "string", "format": "date", "maxLength": 10};
    link: dict[str, any] = {"type": "string", "maxLength": 500};
    words: dict[str, any] = {
        "type": "array",
        "items": {"type": "string", "maxLength": 64},
        "maxItems": 20,
    };
    level: dict[str, any] = {"type": "string", "enum": PRIORITIES};
    reads: dict[str, any] = {"readOnlyHint": True, "openWorldHint": False};
    adds: dict[str, any] = {
        "readOnlyHint": False,
        "destructiveHint": False,
        "idempotentHint": False,
        "openWorldHint": False,
    };
    task_id = described(ident, "The task's id.");
    project_id = described(
        ident, "A project's id from get_workspace. Empty is the default project."
    );
    fields: dict[str, any] = {
        "title": described(line, "The task's title."),
        "notes": described(
            {"type": "string", "maxLength": 20000}, "Notes, as Markdown."
        ),
        "priority": described(level, "High, Medium or Low."),
        "due_date": described(day, "The due date, like 2026-12-31."),
        "start_date": described(day, "The start date, like 2026-12-01."),
        "category": described({"type": "string", "maxLength": 60}, "A category name."),
        "tags": described(words, "Tags, replacing the ones it has."),
        "estimate": described(
            {"type": "number", "minimum": 0, "maximum": 10000}, "An estimate."
        ),
        "issue_link": described(link, "A link to an issue."),
    };
    made = dict(fields);
    made["project_id"] = project_id;
    made["step_id"] = described(
        ident, "A step's id from get_flow_line. Empty is the first step."
    );
    changed = dict(fields);
    changed["task_id"] = task_id;
    changed["pr_link"] = described(link, "A link to a GitHub pull request.");
    return [
        {
            "name": "get_workspace",
            "title": "Workspace",
            "description": "Start here. The workspace's projects and flow line steps, "
                "with the ids the other tools take.",
            "write": False,
            "inputSchema": schema_of({}, []),
            "annotations": reads,
        },
        {
            "name": "get_flow_line",
            "title": "Flow line",
            "description": "The steps a project's tasks travel, in order: each step's "
                "kind (start, active, handoff, blocked, done), the role that owns it, "
                "its entry rules, how many tasks sit on it and the steps it leads to.",
            "write": False,
            "inputSchema": schema_of({"project_id": project_id}, []),
            "annotations": reads,
        },
        {
            "name": "get_board",
            "title": "Board",
            "description": "One project's working set grouped by flow line step: every "
                "open task and the ones finished in the last 7 days.",
            "write": False,
            "inputSchema": schema_of(
                {
                    "project_id": project_id,
                    "limit": described(
                        {"type": "integer", "minimum": 1, "maximum": BOARD_MAX},
                        "The most tasks to return. 200 unless given.",
                    ),
                },
                [],
            ),
            "annotations": reads,
        },
        {
            "name": "list_tasks",
            "title": "List tasks",
            "description": "Search and page tasks, across the workspace or in one "
                "project. scope is working (open plus recently done, the default), "
                "attention (blocked first, then most overdue), done, older (done "
                "before the working window) or all.",
            "write": False,
            "inputSchema": schema_of(
                {
                    "scope": described(
                        {
                            "type": "string",
                            "enum": ["working", "attention", "done", "older", "all"],
                        },
                        "Which tasks. working unless given.",
                    ),
                    "q": described(line, "Words to find in the title."),
                    "project_id": described(ident, "Only this project's tasks."),
                    "step_id": described(ident, "Only tasks on this step."),
                    "priority": described(level, "Only this priority."),
                    "category": described(
                        {"type": "string", "maxLength": 60}, "Only this category."
                    ),
                    "tag": described(
                        {"type": "string", "maxLength": 64}, "Only tasks with this tag."
                    ),
                    "page": described(
                        {"type": "integer", "minimum": 1, "maximum": 10000},
                        "The page, from 1.",
                    ),
                    "page_size": described(
                        {"type": "integer", "minimum": 1, "maximum": PAGE_MAX},
                        "Tasks a page. 50 unless given.",
                    ),
                },
                [],
            ),
            "annotations": reads,
        },
        {
            "name": "get_task",
            "title": "Task",
            "description": "One task in full: notes, checklist items with their ids, "
                "dates and links.",
            "write": False,
            "inputSchema": schema_of({"task_id": task_id}, ["task_id"]),
            "annotations": reads,
        },
        {
            "name": "create_task",
            "title": "Create task",
            "description": "Add a task to a project. Without project_id it goes to the "
                "default project, and without step_id onto the flow line's first step. "
                "A step's entry rule can refuse it, and the answer says why.",
            "write": True,
            "inputSchema": schema_of(made, ["title"]),
            "annotations": adds,
        },
        {
            "name": "update_task",
            "title": "Update task",
            "description": "Change a task's fields. Only the fields given change; an "
                "empty string or an empty list clears one. It does not move the task: "
                "use move_task.",
            "write": True,
            "inputSchema": schema_of(changed, ["task_id"]),
            "annotations": {
                "readOnlyHint": False,
                "destructiveHint": True,
                "idempotentHint": True,
                "openWorldHint": False,
            },
        },
        {
            "name": "move_task",
            "title": "Move task",
            "description": "Move a task to another flow line step. The step's entry "
                "rules apply, and the answer says why when the move is refused. Where "
                "the workspace writes back to GitHub, a move into or out of a done "
                "step closes or reopens the linked issue and the step's labels follow.",
            "write": True,
            "inputSchema": schema_of(
                {
                    "task_id": task_id,
                    "step_id": described(
                        ident, "The step to move it to, from get_flow_line."
                    ),
                },
                ["task_id", "step_id"],
            ),
            "annotations": {
                "readOnlyHint": False,
                "destructiveHint": False,
                "idempotentHint": True,
                "openWorldHint": True,
            },
        },
        {
            "name": "add_checklist_item",
            "title": "Add checklist item",
            "description": "Add an item to a task's checklist.",
            "write": True,
            "inputSchema": schema_of(
                {"task_id": task_id, "text": described(line, "What the item says.")},
                ["task_id", "text"],
            ),
            "annotations": adds,
        },
        {
            "name": "set_checklist_item",
            "title": "Set checklist item",
            "description": "Tick, untick or reword one checklist item. get_task gives "
                "the item ids.",
            "write": True,
            "inputSchema": schema_of(
                {
                    "task_id": task_id,
                    "item_id": described(ident, "The item's id."),
                    "done": described({"type": "boolean"}, "Ticked or not."),
                    "text": described(line, "New words for the item."),
                },
                ["task_id", "item_id"],
            ),
            "annotations": {
                "readOnlyHint": False,
                "destructiveHint": False,
                "idempotentHint": True,
                "openWorldHint": False,
            },
        },
        {
            "name": "finish_step",
            "title": "Finish step",
            "description": "Give this run's verdict on its task's step, with a comment "
                "for the people who follow the task. The run's prompt lists the "
                "verdicts its step offers. On a project that runs on its own the "
                "verdict moves the task once the run ends.",
            "write": True,
            "inputSchema": schema_of(
                {
                    "task_id": task_id,
                    "verdict": described(
                        {"type": "string", "maxLength": 30},
                        "One of the step's verdicts.",
                    ),
                    "comment": described(
                        {"type": "string", "maxLength": 8000},
                        "What it found, as Markdown.",
                    ),
                },
                ["task_id", "verdict", "comment"],
            ),
            "annotations": {
                "readOnlyHint": False,
                "destructiveHint": False,
                "idempotentHint": True,
                "openWorldHint": False,
            },
        },
    ];
}

impl listed_tools(may_write: bool, run_task: str) -> list[dict[str, any]] {
    shown: list[dict[str, any]] = [];
    for tool in tool_list() {
        if (tool["write"] and not may_write)
            or (run_task and tool["name"] in NOT_IN_A_RUN)
            or (not run_task and tool["name"] in RUN_ONLY)
        {
            continue;
        }
        shown.append({
            "name": tool["name"],
            "title": tool["title"],
            "description": tool["description"],
            "inputSchema": tool["inputSchema"],
            "annotations": tool["annotations"],
        });
    }
    return shown;
}

impl find_tool(name: str) -> dict[str, any] {
    for tool in tool_list() {
        if tool["name"] == name {
            return tool;
        }
    }
    return {};
}

impl value_problem(key: str, spec: dict[str, any], value: any) -> str {
    kind = str(spec.get("type") or "");
    if kind == "string" {
        if not isinstance(value, str) {
            return key + " must be a string.";
        }
        allowed = spec.get("enum");
        if isinstance(allowed, list) and value not in allowed {
            return key
                + " must be one of: "
                + ", ".join([str(a) for a in allowed])
                + ".";
        }
        most = int(spec.get("maxLength") or 0);
        if most and len(value) > most {
            return key + " is at most " + str(most) + " characters.";
        }
        if spec.get("format") == "date" and value and iso_day(value) != value {
            return key + " must be a date like 2026-12-31, or empty.";
        }
    } elif kind == "integer" or kind == "number" {
        whole = isinstance(value, int) and not isinstance(value, bool);
        if kind == "integer" and not whole {
            return key + " must be a whole number.";
        }
        if not whole and not isinstance(value, float) {
            return key + " must be a number.";
        }
        if "minimum" in spec and value < spec["minimum"] {
            return key + " is at least " + str(spec["minimum"]) + ".";
        }
        if "maximum" in spec and value > spec["maximum"] {
            return key + " is at most " + str(spec["maximum"]) + ".";
        }
    } elif kind == "boolean" {
        if not isinstance(value, bool) {
            return key + " must be true or false.";
        }
    } elif kind == "array" {
        if not isinstance(value, list) {
            return key + " must be a list.";
        }
        most = int(spec.get("maxItems") or 0);
        if most and len(value) > most {
            return key + " takes at most " + str(most) + " items.";
        }
        inner: dict[str, any] = spec.get("items") or {};
        for item in value {
            problem = value_problem(key, inner, item);
            if problem {
                return "In " + problem;
            }
        }
    }
    return "";
}

impl args_problem(schema: dict[str, any], args: dict[str, any]) -> str {
    props: dict[str, any] = schema.get("properties") or {};
    for key in schema.get("required") or [] {
        if key not in args {
            return "Missing argument: " + str(key) + ".";
        }
    }
    for (key, value) in args.items() {
        if key not in props {
            return "Unknown argument: " + str(key)[:64] + ".";
        }
        problem = value_problem(key, props[key], value);
        if problem {
            return problem;
        }
    }
    return "";
}

impl failed(message: str) -> dict[str, any] {
    return {"ok": False, "message": message};
}

impl done(data: dict[str, any]) -> dict[str, any] {
    return {"ok": True, "data": data};
}

impl lean(row: dict[str, any]) -> dict[str, any] {
    kept: dict[str, any] = {};
    for (key, value) in row.items() {
        if value is None or value == "" or value == [] or value == {} {
            continue;
        }
        kept[key] = value;
    }
    return kept;
}

impl step_names(holder: Root) -> dict[str, str] {
    return {jid(s): s.name for s in steps_of(holder)};
}

impl first_step(holder: Root) -> str {
    steps = steps_of(holder);
    steps.sort(key=lambda (s: WorkflowStep) { jid(s) });
    steps.sort(key=lambda (s: WorkflowStep) { s.sort_order });
    return jid(steps[0]) if steps else "";
}

impl task_line(row: TaskRow, names: dict[str, str]) -> dict[str, any] {
    out: dict[str, any] = {
        "id": row.id,
        "title": row.title,
        "step": names.get(row.step_id, ""),
        "step_id": row.step_id if row.step_id in names else "",
        "status": row.status,
        "priority": row.priority,
        "due_date": row.due_date,
        "start_date": row.start_date,
        "project": row.project_name,
        "project_id": row.project_id,
        "category": row.category,
        "tags": list(row.tags),
        "issue_link": row.issue_link,
        "pr_link": row.pr_link,
        "note": row.note_lead,
        "done_at": row.done_at,
    };
    if row.estimate > 0.0 {
        out["estimate"] = row.estimate;
    }
    if row.checklist_total > 0 {
        out["checklist"] = str(row.checklist_done) + "/" + str(row.checklist_total);
    }
    return lean(out);
}

impl task_detail(view: TaskView, names: dict[str, str]) -> dict[str, any] {
    out = task_line(view, names);
    out.pop("note", None);
    out.pop("checklist", None);
    more: dict[str, any] = {
        "notes": view.notes,
        "checklist": [
            {"id": i.id, "text": i.text, "done": i.done}
            for i in view.checklist
        ],
        "review_due": view.review_due,
        "created_at": view.created_at,
        "updated_at": view.updated_at,
        "github_repo": view.gh_repo,
        "github_issue_state": view.gh_issue_state,
        "pull_request_state": view.pr_state,
    };
    if view.gh_issue_number > 0 {
        more["github_issue"] = view.gh_issue_number;
    }
    out.update(lean(more));
    return out;
}

impl step_line(s: StepView, names: dict[str, str]) -> dict[str, any] {
    arrows: list[dict[str, any]] = [];
    for (i, to) in enumerate(s.next_ids) {
        arrows.append(
            lean({
                "step_id": to,
                "step": names.get(to, ""),
                "label": s.next_labels[i] if i < len(s.next_labels) else "",
                "trigger": s.next_triggers[i] if i < len(s.next_triggers) else "",
                "github_label": (
                    s.next_github_labels[i] if i < len(s.next_github_labels) else ""
                ),
            }),
        );
    }
    out: dict[str, any] = {
        "id": s.id,
        "name": s.name,
        "kind": s.kind,
        "about": s.blurb,
        "owner_role": s.owner,
        "tasks": s.task_count,
        "next": arrows,
    };
    if s.needs_due_date {
        out["needs_due_date"] = True;
    }
    if s.needs_pr {
        out["needs_pull_request"] = True;
    }
    return lean(out);
}

impl text_list(raw: any) -> list[str] {
    if not isinstance(raw, list) {
        return [];
    }
    return [str(item) for item in raw];
}

impl tool_get_workspace(holder: Root, args: dict[str, any]) -> dict[str, any] {
    w = holder spawn GetWorkspace();
    if not w.reports {
        return failed(UNAVAILABLE);
    }
    view = w.reports[0];
    org = organization_of(holder);
    opening = default_project(holder);
    projects: list[dict[str, any]] = [];
    for p in view.projects {
        row: dict[str, any] = {
            "id": jid(p),
            "name": p.name,
            "about": p.description,
            "open_tasks": p.task_total - p.done_total
                if p.task_total > p.done_total
                else 0,
        };
        if not p.active {
            row["archived"] = True;
        }
        projects.append(lean(row));
    }
    return done({
        "organization": org.name if org is not None else "",
        "default_project_id": jid(opening) if opening is not None else "",
        "projects": projects,
        "flow_line": {
            "name": view.flow_name,
            "steps": [{"id": s.id, "name": s.name, "kind": s.kind} for s in view.steps],
        },
        "priorities": list(PRIORITIES),
        "github_connected": view.github_connected,
    });
}

impl tool_get_flow_line(holder: Root, args: dict[str, any]) -> dict[str, any] {
    w = holder spawn GetFlowLine(project_id=str(args.get("project_id") or ""));
    steps: list[StepView] = w.reports[0] if w.reports else [];
    names = {s.id: s.name for s in steps};
    return done({"steps": [step_line(s, names) for s in steps]});
}

impl tool_get_board(holder: Root, args: dict[str, any]) -> dict[str, any] {
    w = holder spawn BoardSnapshot(
        page=1,
        page_size=int(args.get("limit") or BOARD_LIMIT),
        project_id=str(args.get("project_id") or ""),
        with_workspace=True,
    );
    if not w.reports {
        return failed(UNAVAILABLE);
    }
    data = w.reports[0];
    names = {s.id: s.name for s in data.steps};
    opening: dict[str, str] = {};
    held: dict[str, list[dict[str, any]]] = {};
    for s in data.steps {
        held[s.id] = [];
        if s.kind not in opening {
            opening[s.kind] = s.id;
        }
    }
    loose: list[dict[str, any]] = [];
    for row in data.rows {
        key = row.step_id;
        if key not in held {
            key = opening.get(STATUS_KIND.get(row.status, ""), "");
        }
        line = task_line(row, names);
        for dropped in ["step", "step_id", "project", "project_id"] {
            line.pop(dropped, None);
        }
        if key {
            held[key].append(line);
        } else {
            loose.append(line);
        }
    }
    project_name = "";
    for p in data.projects {
        if jid(p) == data.project_id {
            project_name = p.name;
        }
    }
    out: dict[str, any] = {
        "project": {"id": data.project_id, "name": project_name},
        "steps": [
            {"id": s.id, "name": s.name, "kind": s.kind, "tasks": held[s.id]}
            for s in data.steps
        ],
        "older_done": data.older,
    };
    if loose {
        out["no_step"] = loose;
    }
    if data.has_more {
        out["truncated"] = "There are more tasks than the limit. Page them with "
            "list_tasks.";
    }
    return done(out);
}

impl tool_list_tasks(holder: Root, args: dict[str, any]) -> dict[str, any] {
    pid = str(args.get("project_id") or "");
    if pid {
        found = resolve(pid);
        if not (isinstance(found, Project) and owned(holder, found)) {
            return failed("No project with that id. get_workspace lists the projects.");
        }
    }
    w = holder spawn ListTasks(
        scope=str(args.get("scope") or "working"),
        q=str(args.get("q") or ""),
        project_id=pid,
        category=str(args.get("category") or ""),
        tag=str(args.get("tag") or ""),
        priority=str(args.get("priority") or ""),
        column=str(args.get("step_id") or ""),
        page=int(args.get("page") or 1),
        page_size=int(args.get("page_size") or PAGE_SIZE),
    );
    if not w.reports {
        return failed(UNAVAILABLE);
    }
    page = w.reports[0];
    names = step_names(holder);
    return done({
        "tasks": [task_line(r, names) for r in page.rows],
        "page": page.page,
        "page_size": page.page_size,
        "total": page.total,
        "has_more": page.has_more,
    });
}

impl tool_get_task(holder: Root, args: dict[str, any]) -> dict[str, any] {
    w = holder spawn GetTask(task_id=str(args["task_id"]));
    if not w.reports {
        return failed(NO_TASK);
    }
    return done({"task": task_detail(w.reports[0], step_names(holder))});
}

impl tool_create_task(holder: Root, args: dict[str, any]) -> dict[str, any] {
    title = str(args["title"]).strip();
    if not title {
        return failed("A task needs a title.");
    }
    pid = str(args.get("project_id") or "");
    if pid {
        found = resolve(pid);
        if not (isinstance(found, Project) and owned(holder, found)) {
            return failed("No project with that id. get_workspace lists the projects.");
        }
        if not found.active {
            return failed("That project is archived.");
        }
    } else {
        opening = default_project(holder);
        if opening is None {
            return failed(
                "This workspace has no active project. Make one in Flowline first."
            );
        }
        pid = jid(opening);
    }
    sid = str(args.get("step_id") or "") or first_step(holder);
    due = str(args.get("due_date") or "");
    if sid {
        step = resolve(sid);
        if not (isinstance(step, WorkflowStep) and owned(holder, step)) {
            return failed(NO_STEP);
        }
        refused = step.refusal(due, "");
        if refused {
            return failed("Not created: " + refused + ".");
        }
    }
    w = holder spawn CreateTask(
        title=title,
        category=str(args.get("category") or ""),
        tags=text_list(args.get("tags")),
        estimate=float(args.get("estimate") or 0.0),
        priority=str(args.get("priority") or "Medium"),
        step_id=sid,
        due_date=due,
        start_date=str(args.get("start_date") or ""),
        notes=str(args.get("notes") or ""),
        issue_link=str(args.get("issue_link") or ""),
        project_id=pid,
    );
    if not w.reports {
        return failed(UNAVAILABLE);
    }
    made = w.reports[0];
    out: dict[str, any] = {"task": task_detail(made, step_names(holder))};
    if made.issue_note {
        out["note"] = made.issue_note;
    }
    return done(out);
}

impl tool_update_task(holder: Root, args: dict[str, any]) -> dict[str, any] {
    tid = str(args["task_id"]);
    seen = holder spawn GetTask(task_id=tid);
    if not seen.reports {
        return failed(NO_TASK);
    }
    was = seen.reports[0];
    title = str(args["title"]).strip() if "title" in args else was.title;
    if not title {
        return failed("A task needs a title.");
    }
    pr = str(args["pr_link"]).strip() if "pr_link" in args else was.pr_link;
    if pr and not is_pr_link(pr) {
        return failed(BAD_PR);
    }
    w = holder spawn UpdateTask(
        task_id=tid,
        title=title,
        category=str(args["category"]) if "category" in args else was.category,
        tags=text_list(args["tags"]) if "tags" in args else list(was.tags),
        estimate=float(args["estimate"]) if "estimate" in args else was.estimate,
        priority=str(args["priority"]) if "priority" in args else was.priority,
        status=was.status,
        step_id=was.step_id,
        due_date=str(args["due_date"]) if "due_date" in args else was.due_date,
        start_date=str(args["start_date"]) if "start_date" in args else was.start_date,
        notes=str(args["notes"]) if "notes" in args else was.notes,
        issue_link=str(args["issue_link"]) if "issue_link" in args else was.issue_link,
        pr_link=pr,
        review_due=was.review_due,
        project_id=was.project_id,
    );
    if not w.reports {
        return failed(NO_TASK);
    }
    return done({"task": task_detail(w.reports[0], step_names(holder))});
}

impl tool_move_task(holder: Root, args: dict[str, any]) -> dict[str, any] {
    sid = str(args["step_id"]);
    step = resolve(sid);
    if not (isinstance(step, WorkflowStep) and owned(holder, step)) {
        return failed(NO_STEP);
    }
    w = holder spawn MoveTask(task_id=str(args["task_id"]), step_id=sid);
    if not w.reports {
        return failed(NO_TASK);
    }
    view = w.reports[0];
    if view.refused {
        return failed("The task stayed where it was: " + view.refused + ".");
    }
    return done({"task": task_detail(view, step_names(holder))});
}

impl tool_add_checklist_item(holder: Root, args: dict[str, any]) -> dict[str, any] {
    text = str(args["text"]).strip()[:CHECKLIST_TEXT_MAX];
    if not text {
        return failed("Say what the item is.");
    }
    w = holder spawn AddChecklistItem(task_id=str(args["task_id"]), text=text);
    if not w.reports {
        return failed(NO_TASK);
    }
    view = w.reports[0];
    if not view.checklist or view.checklist[-1].text != text {
        return failed(
            "This task's checklist is full: it holds " + str(CHECKLIST_MAX) + " items."
        );
    }
    return done({"task": task_detail(view, step_names(holder))});
}

impl tool_set_checklist_item(holder: Root, args: dict[str, any]) -> dict[str, any] {
    if "done" not in args and "text" not in args {
        return failed("Give done, text or both.");
    }
    iid = str(args["item_id"]);
    ticked = "";
    if "done" in args {
        ticked = "yes" if args["done"] else "no";
    }
    w = holder spawn SetChecklistItem(
        task_id=str(args["task_id"]),
        item_id=iid,
        done=ticked,
        text=str(args.get("text") or ""),
    );
    if not w.reports {
        return failed(NO_TASK);
    }
    view = w.reports[0];
    if iid not in [i.id for i in view.checklist] {
        return failed(
            "No checklist item with that id on this task. get_task lists them."
        );
    }
    return done({"task": task_detail(view, step_names(holder))});
}

impl tool_finish_step(
    holder: Root, run_id: str, args: dict[str, any]
) -> dict[str, any] {
    said = give_verdict(holder, run_id, str(args["verdict"]), str(args["comment"]));
    if not said["ok"] {
        return failed(str(said["message"]));
    }
    return done({
        "verdict": said["verdict"],
        "verdicts": said["offered"],
        "moves": said["moves"],
        "note": said["note"],
    });
}

impl run_tool(holder: Root, name: str, args: dict[str, any]) -> dict[str, any] {
    if name == "get_workspace" {
        return tool_get_workspace(holder, args);
    }
    if name == "get_flow_line" {
        return tool_get_flow_line(holder, args);
    }
    if name == "get_board" {
        return tool_get_board(holder, args);
    }
    if name == "list_tasks" {
        return tool_list_tasks(holder, args);
    }
    if name == "get_task" {
        return tool_get_task(holder, args);
    }
    if name == "create_task" {
        return tool_create_task(holder, args);
    }
    if name == "update_task" {
        return tool_update_task(holder, args);
    }
    if name == "move_task" {
        return tool_move_task(holder, args);
    }
    if name == "add_checklist_item" {
        return tool_add_checklist_item(holder, args);
    }
    if name == "set_checklist_item" {
        return tool_set_checklist_item(holder, args);
    }
    return failed(UNAVAILABLE);
}

impl run_project(holder: Root, run_task: str) -> str {
    w = holder spawn GetTask(task_id=run_task);
    return str(w.reports[0].project_id) if w.reports else "";
}

impl run_reads(name: str, args: dict[str, any], scope: str) -> str {
    if not scope {
        return NO_TASK;
    }
    if name in BY_PROJECT {
        asked = str(args.get("project_id") or "");
        if asked and asked != scope {
            return OWN_PROJECT + scope + ".";
        }
        args["project_id"] = scope;
    }
    return "";
}

impl only_own(name: str, out: dict[str, any], scope: str) -> dict[str, any] {
    if not out.get("ok") {
        return out;
    }
    data = out["data"];
    if name == "get_task" and data["task"].get("project_id") != scope {
        return failed(OWN_PROJECT + scope + ".");
    }
    if name == "get_workspace" {
        data["projects"] = [p for p in data["projects"] if p["id"] == scope];
        data["default_project_id"] = scope;
    }
    return out;
}

impl call_tool(
    holder: Root,
    name: str,
    args: dict[str, any],
    may_write: bool,
    run_task: str,
    run_id: str = "",
) -> dict[str, any] {
    tool = find_tool(name);
    if not tool {
        return {"ok": False, "unknown": True, "message": "Unknown tool: " + name[:64]};
    }
    if tool["write"] and not may_write {
        return failed(READ_ONLY);
    }
    if run_task and name in NOT_IN_A_RUN {
        return failed("A run may not use " + name + ".");
    }
    if not run_id and name in RUN_ONLY {
        return failed("Only a coding run may use " + name + ".");
    }
    problem = args_problem(tool["inputSchema"], args);
    if problem {
        return failed(problem);
    }
    if run_task and tool["write"] and args.get("task_id") != run_task {
        return failed("This run may change only its own task, " + run_task + ".");
    }
    if name == "finish_step" {
        return tool_finish_step(holder, run_id, args);
    }
    if tool["write"] {
        return run_tool(holder, name, args);
    }
    try {
        scope = run_project(holder, run_task) if run_task else "";
        if run_task {
            refused = run_reads(name, args, scope);
            if refused {
                return failed(refused);
            }
        }
        out = run_tool(holder, name, args);
        return only_own(name, out, scope) if scope else out;
    } except Exception as e {
        tool_log().warning(
            "mcp: " + name + " raised " + type(e).__name__ + ": " + str(e)
        );
        return failed(UNAVAILABLE);
    }
}

impl tool_log -> logging.Logger {
    return logging.getLogger("flowline.mcp");
}
