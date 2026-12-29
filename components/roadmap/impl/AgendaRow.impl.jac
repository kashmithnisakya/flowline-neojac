impl AgendaRow(
    it: dict[str, any], today: str, onOpen: Callable[[str], any]
) -> JsxElement {
    t: TaskRow = it["t"];
    first: str = it["first"];
    last: str = it["last"];
    step: str = it["step"];
    done = t.status == "Done";
    late = dueTone(t.due_date, t.status, today) == "overdue";
    overdue = dueLabel(t.due_date, t.status, today) if late else "";
    stuck = (it["kind"] == "blocked" or t.status == "Blocked") and not done;
    when = whenOf(first, last, it["part"], it["week"], today);
    if late {
        when = "Due " + prettyDay(t.due_date[:10]) + " · " + overdue;
    }
    dates = prettyDay(first)
        if first == last
        else prettyDay(first) + " to " + prettyDay(last);
    return <div
        data-step={it["stepKey"] if it["lead"] else None}
        className="scroll-mt-[calc(var(--phone-bar)+var(--line-h))] border-b border-border-subtle"
    >
        <button
            type="button"
            tabIndex={0}
            data-task-card={t.id}
            className="grid w-full grid-cols-[auto_minmax(0,1fr)] gap-x-2 px-3 py-2 text-left hover:bg-bg-hover focus-visible:-outline-offset-2 active:bg-bg-hover"
            onClick={lambda { onOpen(t.id) }}
        >
            <span className="flex h-[18px] shrink-0 items-center">
                <StepIcon color={it["color"]} kind={it["kind"]} />
            </span>
            <span className="min-w-0">
                <span
                    data-agenda-title="true"
                    className="line-clamp-3 text-ui leading-[18px] font-medium break-words"
                >{t.title}</span>
                <span
                    className="mt-0.5 block truncate text-meta leading-4 text-text-secondary"
                >
                    <span
                        className={"num" + (" font-medium text-danger" if late else "")}
                    >
                        {
                            if late {
                                <ClockIcon
                                    key="late"
                                    className="mr-1 inline align-[-1px]"
                                />
                            }
                        }
                        {when}
                    </span>
                    {" · "
                        + step
                        + (" · Blocked" if stuck and it["kind"] != "blocked" else "")}
                    <span className="sr-only">{", " + dates + ","}</span>
                </span>
            </span>
            <span className="col-start-2">
                <WeekBar
                    first={first}
                    last={last}
                    week={it["week"]}
                    tone={"done" if done else ("late" if late else "open")}
                />
            </span>
        </button>
    </div>;
}
