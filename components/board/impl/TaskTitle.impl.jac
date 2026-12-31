impl TaskTitle(task: TaskRow, color: str, kind: str, alert: str) -> JsxElement {
    total = task.checklist_total;
    return <div
        className="flex min-w-0 flex-1 items-start gap-3 max-lg:col-start-1 max-lg:row-start-1 lg:col-span-2 lg:items-center"
    >
        <span className="mt-[3px] flex w-4 shrink-0 justify-center lg:mt-0">
            <StepIcon color={color} kind={kind} size={14} />
        </span>
        <div className="flex min-w-0 flex-col gap-0.5">
            <div className="flex min-w-0 items-center gap-x-2">
                <button
                    type="button"
                    tabIndex={0}
                    data-task-open={task.id}
                    className={"min-w-0 cursor-pointer truncate text-left text-ui leading-snug font-medium outline-none " + ("text-muted-foreground" if task.status == "Done" else "")}
                >{task.title}</button>
                {
                    if task.priority == "High" {
                        <span
                            key="high"
                            title="High priority"
                            className="hidden shrink-0 lg:inline-flex"
                        ><PriorityIcon priority="High" /></span>
                    }
                }
                {
                    if total > 0 {
                        <span
                            key="ck"
                            className="hidden shrink-0 text-meta lg:inline-flex"
                        >
                            <ChecklistCount done={task.checklist_done} total={total} />
                        </span>
                    }
                }
                {
                    if task.category {
                        <span
                            key="cat"
                            className="shrink-0 truncate text-meta text-text-tertiary max-lg:hidden"
                        >{task.category}</span>
                    }
                }
            </div>
            {
                if alert {
                    <span
                        key="alert"
                        className="text-meta text-destructive max-lg:hidden"
                    >{alert}</span>
                }
            }
        </div>
    </div>;
}
