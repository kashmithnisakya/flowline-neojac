impl _range(from_date: str, to_date: str) -> tuple[str, str] {
    today = now_iso()[:10];
    return (from_date or today, to_date or today);
}

impl _llm_failed(what: str, e: Exception) {
    logging.getLogger("flowline.assistant").error(
        "assistant %s failed: %s: %s. Check OPENAI_API_KEY and JAC_LLM_MODEL where the server runs "
        "and the model account's credits, then restart the server.",
        what,
        type(e).__name__,
        e,
    );
}

impl told(text: str) -> AssistantReply {
    return AssistantReply(kind="answer", text=text);
}

impl same_name(given: str, names: list[str]) -> str {
    want = given.strip().casefold();
    if not want {
        return "";
    }
    for name in names {
        if name.strip().casefold() == want {
            return name;
        }
    }
    near = [name for name in names if want in name.casefold().split()];
    return near[0] if len(near) == 1 else "";
}

impl named(titles: list[str]) -> str {
    shown = ["“" + t + "”" for t in titles[:NAMED_MAX]];
    more = len(titles) - len(shown);
    return ", ".join(shown) + (" and " + str(more) + " more" if more > 0 else "");
}

impl board_steps(holder: Root) -> list[WorkflowStep] {
    steps = steps_of(holder);
    steps.sort(key=lambda (s: WorkflowStep) { jid(s) });
    steps.sort(key=lambda (s: WorkflowStep) { s.sort_order });
    return steps;
}

impl step_names(steps: list[WorkflowStep]) -> list[str] {
    return [s.name for s in steps] if steps else list(STATUSES);
}

impl board_projects(holder: Root, scope_id: str) -> list[Project] {
    live = [p for p in projects_of(holder) if p.active];
    live.sort(key=lambda (p: Project) { jid(p) });
    live.sort(key=lambda (p: Project) { p.name.lower() });
    live.sort(key=lambda (p: Project) { p.created_at });
    live.sort(key=lambda (p: Project) { 0 if jid(p) == scope_id else 1 });
    return live;
}

impl board_tasks(holder: Root) -> list[Task] {
    ensure_tallies(holder);
    rows = working_tasks(holder, done_cutoff(BOARD_DONE_DAYS));
    rows.sort(key=lambda (t: Task) { jid(t) });
    order_working(rows);
    return rows;
}

impl calendar(today: str) -> list[DayName] {
    first = datetime.date.fromisoformat(today);
    days: list[DayName] = [];
    for ahead in range(CALENDAR_DAYS) {
        day = first + datetime.timedelta(days=ahead);
        days.append(DayName(date=day.isoformat(), weekday=day.strftime("%A")));
    }
    return days;
}

impl board_facts(holder: Root, scope_id: str, today: str, moving: bool) -> BoardFacts {
    steps = board_steps(holder);
    projects = board_projects(holder, scope_id);
    tasks: list[BoardTask] = [];
    categories: list[str] = [];
    if moving {
        step_of = {jid(s): s.name for s in steps};
        project_of = {jid(p): p.name for p in projects};
        for t in board_tasks(holder)[:BOARD_TASKS_MAX] {
            tasks.append(
                BoardTask(
                    title=t.title,
                    step=step_of[t.step_id] if t.step_id in step_of else t.status,
                    project=project_of[t.project_id] if t.project_id in project_of else "",
                ),
            );
        }
    } else {
        categories = categories_of(holder);
    }
    return BoardFacts(
        today=today,
        days=[] if moving else calendar(today),
        steps=step_names(steps),
        projects=[p.name for p in projects],
        people=[] if moving else [m.full_name() for m in members_of(holder) if m.active],
        categories=categories,
        tasks=tasks,
    );
}

impl tasks_called(tasks: list[Task], given: str) -> list[Task] {
    want = given.strip().casefold();
    if not want {
        return [];
    }
    exact = [t for t in tasks if t.title.strip().casefold() == want];
    return exact or [t for t in tasks if want in t.title.casefold()];
}

impl task_proposal(holder: Root, scope_id: str, draft: TaskDraft) -> AssistantReply {
    title = draft.title.strip();
    if not title {
        return told("Say what the task is, for example “Add a task to fix the coupon field”.");
    }
    projects = board_projects(holder, scope_id);
    if not projects {
        return told("Create a project first: a task belongs to one.");
    }
    steps = board_steps(holder);
    landing = same_name(draft.step, step_names(steps));
    chosen: WorkflowStep | None = None;
    for s in steps {
        if chosen is None and (s.name == landing if landing else s.kind == "start") {
            chosen = s;
        }
    }
    if chosen is None and steps {
        chosen = steps[0];
    }
    due = iso_day(draft.due_date);
    why = chosen.refusal(due, "") if chosen is not None else "";
    if chosen is not None and why {
        return told("“" + title + "” cannot be added: " + why + ".");
    }
    confidence = draft.confidence.strip().lower();
    return AssistantReply(
        kind="change",
        proposal=ProposedAction(
            kind="create_task",
            title=title,
            project=same_name(draft.project, [p.name for p in projects]) or projects[0].name,
            assignee=same_name(
                draft.assignee, [m.full_name() for m in members_of(holder) if m.active]
            ),
            status=(
                (KIND_STATUS[chosen.kind] if chosen.kind in KIND_STATUS else "In Progress")
                    if chosen is not None
                    else landing
            ),
            priority=same_name(draft.priority, PRIORITIES),
            category=same_name(draft.category, categories_of(holder)),
            due_date=due,
            note=draft.note.strip(),
            confidence=confidence if confidence in CONFIDENCES else "",
            step=chosen.name if chosen is not None else landing,
            step_id=jid(chosen) if chosen is not None else "",
        ),
    );
}

impl move_proposal(holder: Root, draft: MoveDraft) -> AssistantReply {
    said = draft.task.strip();
    found = tasks_called(board_tasks(holder), said);
    if not found {
        return told(
            "No task on the board is called “" + said + "”. Name it as the board does."
                if said
                else "Say which task to move, by its title on the board.",
        );
    }
    if len(found) > 1 {
        return told(
            "More than one task matches “"
                + said
                + "”: "
                + named([t.title for t in found])
                + ". Say which one.",
        );
    }
    task = found[0];
    steps = board_steps(holder);
    names = step_names(steps);
    landing = same_name(draft.step, names);
    if not landing {
        return told("Say which step to move “" + task.title + "” to: " + ", ".join(names) + ".");
    }
    chosen: WorkflowStep | None = None;
    for s in steps {
        if chosen is None and s.name == landing {
            chosen = s;
        }
    }
    there = task.step_id == jid(chosen) if chosen is not None else task.status == landing;
    if there {
        return told("“" + task.title + "” is already on " + landing + ".");
    }
    why = chosen.refusal(task.due_date, task.pr_link) if chosen is not None else "";
    if why {
        return told("“" + task.title + "” cannot move: " + why + ".");
    }
    homes = {jid(p): p.name for p in projects_of(holder)};
    confidence = draft.confidence.strip().lower();
    return AssistantReply(
        kind="change",
        proposal=ProposedAction(
            kind="move_task",
            title=task.title,
            project=homes[task.project_id] if task.project_id in homes else "",
            assignee="",
            status=(
                (KIND_STATUS[chosen.kind] if chosen.kind in KIND_STATUS else "In Progress")
                    if chosen is not None
                    else landing
            ),
            priority="",
            category="",
            due_date="",
            note=draft.note.strip(),
            confidence=confidence if confidence in CONFIDENCES else "",
            step=landing,
            step_id=jid(chosen) if chosen is not None else "",
            task_id=jid(task),
        ),
    );
}

impl propose(holder: Root, said: str, moving: bool, scope_id: str, today: str) -> AssistantReply {
    day = iso_day(today) or now_iso()[:10];
    board = board_facts(holder, scope_id, day, moving);
    if moving {
        return move_proposal(holder, draft_move(said, board));
    }
    return task_proposal(holder, scope_id, draft_task(said, board));
}

impl AskOrPropose.route with Root entry {
    said = self.message.strip();
    if not said {
        disengage;
    }
    try {
        intent = read_intent(said);
        if intent.add_task or intent.move_task {
            report propose(here, said, not intent.add_task, self.project_id, self.to_date);
        } else {
            (start, end) = _range(self.from_date, self.to_date);
            report told(answer_question(said, build_snapshot(here, start, end)));
        }
    } except Exception as e {
        _llm_failed("message", e);
    }
}

impl AskAssistant.ask with Root entry {
    if not self.question.strip() {
        disengage;
    }
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        report answer_question(self.question.strip(), snapshot);
    } except Exception as e {
        _llm_failed("answer", e);
    }
}

impl WriteStandup.compose with Root entry {
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        report write_standup(snapshot, self.period);
    } except Exception as e {
        _llm_failed("standup note", e);
    }
}

impl ProposeAction.suggest with Root entry {
    said = self.instruction.strip();
    if not said {
        disengage;
    }
    try {
        intent = read_intent(said);
        reply = propose(here, said, not intent.add_task, self.project_id, self.to_date)
            if intent.add_task or intent.move_task
            else told("That does not ask for a task to be added or moved.");
    } except Exception as e {
        _llm_failed("proposal", e);
        disengage;
    }
    if reply.proposal is not None {
        report reply.proposal;
    } else {
        report ProposedAction(
            kind="none",
            title="",
            project="",
            assignee="",
            status="",
            priority="",
            category="",
            due_date="",
            note=reply.text,
            confidence="",
        );
    }
}
