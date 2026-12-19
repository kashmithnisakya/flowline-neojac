impl TaskLine(
    task: TaskRow,
    today: str,
    color: str,
    kind: str,
    selected: bool,
    columnKey: str,
    doneKey: str,
    route: dict[str, any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropBeside: Callable[[str, str, bool], any],
) -> JsxElement {
    has moveOpen: bool = False;

    merged = suggestsDone(task) and doneKey != "";

    return <RowShell
        taskId={task.id}
        onOpen={lambda { onOpen(task) }}
        onMoveKey={lambda { moveOpen = True; }}
        onDropBeside={onDropBeside}
        className={"relative grid cursor-pointer gap-1 rounded-md pr-11 pl-2 select-none max-lg:h-16 max-lg:grid-cols-[minmax(0,1fr)_auto] max-lg:content-center max-lg:gap-x-3 max-lg:gap-y-0.5 hover:bg-bg-hover has-[[data-task-open]:focus-visible]:ring-2 has-[[data-task-open]:focus-visible]:ring-focus-ring lg:h-10 lg:items-center lg:gap-x-3 lg:pr-2 " + ROW_COLUMNS + (" bg-bg-selected" if selected else "")}
    >
        <TaskTitle task={task} color={color} kind={kind} alert={alertLine(task, today)} />
        <TaskMetaLine
            task={task}
            today={today}
            alert={alertLine(task, today)}
            merged={merged}
            onMarkDone={lambda (tid: str) { onMove(task, doneKey) }}
        />
        <span
            data-row-who="true"
            className="col-start-2 row-span-2 row-start-1 flex items-center lg:hidden"
        >
            {
                if len(task.assignee_names) > 0 {
                    <AvatarStack
                        key="who"
                        names={task.assignee_names}
                        max={3 if len(task.assignee_names) == 3 else 2}
                    />
                } else {
                    <EmptyAvatar key="none" />
                }
            }
        </span>
        <span className="hidden lg:contents"><TaskCells task={task} today={today} /></span>
        <span
            className="absolute inset-y-0 right-1.5 flex items-center lg:static lg:block lg:justify-self-end"
        >
            <RowMove
                task={task}
                open={moveOpen}
                onOpenChange={lambda (o: bool) { moveOpen = o; }}
                columnKey={columnKey}
                route={route}
                onMove={onMove}
            />
        </span>
        {
            if merged {
                <div key="merged" className="pl-10 max-lg:hidden lg:col-span-full">
                    <GitHubChip
                        task={task}
                        onMarkDone={lambda (tid: str) { onMove(task, doneKey) }}
                    />
                </div>
            }
        }
    </RowShell>;
}
