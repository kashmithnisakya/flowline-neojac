impl TaskMetaLine(
    task: TaskRow,
    today: str,
    alert: str,
    merged: bool,
    onMarkDone: Callable[[str], any],
) -> JsxElement {
    parts: list[str] = [];
    if task.category {
        parts.append(task.category);
    }
    if task.priority == "High" {
        parts.append("High");
    }
    num = ghNumber(task);
    if num > 0 {
        parts.append("#" + str(num));
    }
    rest = " · ".join(parts);
    return <div
        data-row-facts="true"
        className="flex h-[22px] min-w-0 items-center gap-2 text-ui text-muted-foreground max-lg:col-start-1 max-lg:row-start-2 max-lg:pl-7 lg:hidden"
    >
        <span className={"truncate " + ("shrink-0" if merged else "min-w-0 flex-1")}>
            <span
                className={"font-medium text-destructive" if isLate(task, today) else ("text-foreground" if task.due_date and task.status != "Done" else "")}
            >
                {
                    if isLate(task, today) {
                        <ClockIcon key="late" className="mr-1 inline align-[-1px]" />
                    }
                }
                {dateFact(task, today)}
            </span>
            {
                if task.checklist_total > 0 {
                    <span key="ck">
                        {" · "}
                        <span className="inline-flex align-middle">
                            <ChecklistCount
                                done={task.checklist_done}
                                total={task.checklist_total}
                            />
                        </span>
                    </span>
                }
            }
            {
                if alert and not merged {
                    <span key="why" className="text-destructive">{" · " + alert}</span>
                }
            }
            {(" · " + rest) if rest and not merged else (" ·" if merged else "")}
        </span>
        {
            if merged {
                <GitHubChip key="merged" task={task} onMarkDone={onMarkDone} />
            } else {
                <AiChip key="ai" task={task} />
            }
        }
    </div>;
}
