impl AgendaRow(it: dict[str, any], today: str, onOpen: Callable[[str], any]) -> JsxElement {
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
    dates = prettyDay(first) if first == last else prettyDay(first) + " to " + prettyDay(last);
    return <div
        data-step={it["stepKey"] if it["lead"] else None}
        className="scroll-mt-[calc(var(--phone-bar)+var(--line-h))] border-b border-border-subtle"
    >
        <button
            type="button"
            tabIndex={0}
            data-task-card={t.id}
            className="grid w-full grid-cols-[auto_minmax(0,1fr)_auto] gap-x-2.5 px-3 py-2 text-left hover:bg-bg-hover focus-visible:-outline-offset-2 active:bg-bg-hover"
            onClick={lambda { onOpen(t.id) }}
        >
            <span className="flex h-[18px] shrink-0 items-center">
                <StepIcon color={it["color"]} kind={it["kind"]} />
            </span>
            <span className="min-w-0">
                <span
                    data-agenda-title="true"
                    className="line-clamp-3 text-[13px] leading-[18px] font-medium break-words"
                >{t.title}</span>
                <span className="mt-0.5 block truncate text-[12px] leading-4 text-text-secondary">
                    <span className={"num" + (" font-medium text-danger" if late else "")}>
                        {when}
                    </span>
                    {" · " + step + (" · Blocked" if stuck and it["kind"] != "blocked" else "")}
                    <span className="sr-only">{", " + dates + ","}</span>
                </span>
            </span>
            <span className="flex h-9 shrink-0 items-center">
                {
                    if len(t.assignee_names) > 0 {
                        <AvatarStack key="who" names={t.assignee_names} max={2} />
                    } else {
                        <EmptyAvatar key="nobody" label="Nobody assigned" size="xs" />
                    }
                }
            </span>
            <span className="col-span-2 col-start-2">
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
