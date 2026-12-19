impl githubColumn(rows: list[TaskRow], connected: bool) -> bool {
    if connected {
        return True;
    }
    for t in rows {
        if ghNumber(t) > 0 {
            return True;
        }
    }
    return False;
}

impl aiColumn(rows: list[TaskRow], steps: list[StepView]) -> bool {
    for s in steps {
        if len(s.ai) > 0 {
            return True;
        }
    }
    for t in rows {
        if t.ai_state != "" {
            return True;
        }
    }
    return False;
}

impl roleOf(owner: str) -> str {
    return "" if owner == "anyone" else owner;
}

impl RoleChip(role: str, working: bool = False) -> JsxElement {
    return <span
        data-role-chip={role}
        data-working={"true" if working else None}
        className={"role-chip" + (" role-chip-ai" if working else "")}
        title={(role + ": its agent is working on this") if working else role}
    ><span className="truncate">{role}</span></span>;
}

impl TaskCells(task: TaskRow, today: str, role: str) -> JsxElement {
    num = ghNumber(task);
    due = dueWords(task.due_date, task.status, today);
    return <>
        <span data-col="0" className="flex min-w-0 items-center">
            {
                if role {
                    <RoleChip key="role" role={role} working={task.ai_state == "coding"} />
                }
            }
        </span>
        <span
            data-col="1"
            className={"num truncate text-meta " + ("font-medium text-danger" if isLate(task, today) else ("font-medium text-text-primary" if due == "Today" else "text-text-secondary"))}
        >{due}</span>
        <span data-col="2" className="min-w-0 truncate">
            {
                if num > 0 {
                    <a
                        key="gh"
                        href={ghHref(task)}
                        target="_blank"
                        rel="noreferrer"
                        tabIndex={-1}
                        draggable={False}
                        className={"num text-meta text-text-tertiary hover:text-text-primary hover:underline" + (" line-through" if task.gh_issue_state == "closed" else "")}
                        onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}
                    >
                        {("PR #" if task.gh_issue_number == 0 and task.pr_number > 0 else "#")
                            + str(num)}
                    </a>
                }
            }
        </span>
        <span data-col="3" className="flex min-w-0 items-center"><AiChip task={task} /></span>
    </>;
}
