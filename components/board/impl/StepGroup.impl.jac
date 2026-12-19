impl StepGroup(
    columnKey: str,
    label: str,
    kind: str,
    color: str,
    tasks: list[TaskRow],
    open: bool,
    overdue: int,
    today: str,
    selectedId: str,
    doneKey: str,
    route: dict[str, any],
    onToggle: Callable[[], any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropTask: Callable[[str, str], any],
    onDropBeside: Callable[[str, str, bool], any],
    onAdd: Callable[[str], any] | None = None,
    empty: str = "No tasks yet",
    fold: str = "",
    footer: any = None,
    owner: str = "",
    ai: list[str] = [],
    proposal: any = None,
) -> JsxElement {
    return <StepDrop
        columnKey={columnKey}
        label={label}
        folded={bool(fold)}
        onDropTask={onDropTask}
    >
        {
            if fold {
                <EmptyStep
                    key="fold"
                    label={label}
                    color={color}
                    kind={kind}
                    note={fold}
                    onAdd={(lambda { onAdd(columnKey) }) if onAdd else None}
                />
            } else {
                <StepHeader
                    key="head"
                    label={label}
                    color={color}
                    kind={kind}
                    count={len(tasks)}
                    overdue={overdue}
                    open={open}
                    onToggle={onToggle}
                    onAdd={(lambda { onAdd(columnKey) }) if onAdd else None}
                    owner={owner}
                    ai={ai}
                />
            }
        }
        {
            if open and not fold {
                <div key="rows" className="flex flex-col divide-y divide-border/55">
                    {proposal}
                    {
                        if len(tasks) > 0 {
                            <ul
                                key="tasks"
                                role="list"
                                className="flex flex-col divide-y divide-border/55"
                            >
                                {
                                    for t in tasks {
                                        <TaskLine
                                            key={t.id}
                                            task={t}
                                            today={today}
                                            color={color}
                                            kind={kind}
                                            selected={t.id == selectedId}
                                            columnKey={columnKey}
                                            doneKey={doneKey}
                                            role={roleOf(owner)}
                                            route={route}
                                            onOpen={onOpen}
                                            onMove={onMove}
                                            onDropBeside={onDropBeside}
                                        />
                                    }
                                }
                            </ul>
                        }
                    }
                    {
                        if len(tasks) == 0 and not proposal {
                            <p key="empty" className="py-3 pl-8 text-ui text-subtle">{empty}</p>
                        }
                    }
                    {footer}
                </div>
            }
        }
    </StepDrop>;
}
