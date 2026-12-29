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

impl TaskCells(task: TaskRow, today: str) -> JsxElement {
    num = ghNumber(task);
    due = dueWords(task.due_date, task.status, today);
    return <>
        <span
            data-col="0"
            className={"num flex min-w-0 items-center gap-1 text-meta " + ("font-medium text-danger" if isLate(task, today) else ("font-medium text-text-primary" if due == "Today" else "text-text-secondary"))}
        >
            {
                if isLate(task, today) {
                    <ClockIcon key="late" />
                }
            }
            <span className="truncate">{due}</span>
        </span>
        <span data-col="1" className="min-w-0 truncate">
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
                        {(
                            "PR #"
                                if task.gh_issue_number == 0 and task.pr_number > 0
                                else "#"
                        )
                            + str(num)}
                    </a>
                }
            }
        </span>
        <span data-col="2" className="flex min-w-0 items-center">
            <AiChip task={task} />
        </span>
    </>;
}
