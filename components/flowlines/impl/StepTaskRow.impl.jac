impl StepTaskRow(
    task: TaskRow, today: str, onOpen: Callable[[str], any] = None
) -> JsxElement {
    return <button
        type="button"
        className="-mx-2 flex min-h-9 w-[calc(100%+1rem)] items-center gap-2 rounded-md px-2 py-2 text-left transition-colors duration-150 hover:bg-bg-hover focus-visible:bg-bg-hover"
        onClick={lambda {
            if onOpen {
                launch(onOpen(task.id));
            }
        }}
    >
        <span className="min-w-0 flex-1 text-ui leading-5">{task.title}</span>
        {
            if task.priority {
                <PriorityIcon key="prio" priority={task.priority} />
            }
        }
        {
            if task.due_date {
                <span
                    key="due"
                    className={"num flex shrink-0 items-center gap-1 text-meta whitespace-nowrap " + DUE_TINT[dueTone(task.due_date, task.status, today)]}
                    title={"Due " + prettyDay(task.due_date)}
                >
                    {
                        if dueTone(task.due_date, task.status, today) == "overdue" {
                            <ClockIcon key="late" />
                        }
                    }
                    {dueLabel(task.due_date, task.status, today)}
                </span>
            }
        }
    </button>;
}
