impl RoadmapRow(
    t: TaskRow,
    first: str,
    last: str,
    blocked: bool,
    win: dict[str, any],
    onOpen: Callable[[str], any],
) -> JsxElement {
    today: str = win["today"];
    late = dueTone(t.due_date, t.status, today) == "overdue";
    lateWords = dueLabel(t.due_date, t.status, today) if late else "";
    dates = prettyDay(first)
        if first == last
        else prettyDay(first) + " to " + prettyDay(last);
    stuck = blocked and t.status != "Done";
    flags = (", " + lateWords if late else "") + (", blocked" if stuck else "");
    behind = daysUntil(today, t.due_date) if late else 0;
    words = t.title;
    if t.status == "Done" {
        words = "✓ " + t.title;
    } elif late {
        words = t.title
            + " · "
            + str(behind)
            + (" day late" if behind == 1 else " days late");
    }
    return <button
        type="button"
        data-task-card={t.id}
        className="group relative flex h-10 max-lg:h-[45px] w-full items-center border-b border-border-subtle text-left outline-none"
        title={t.title + ": " + dates + flags}
        aria-label={"Open " + t.title + ", " + dates + flags}
        onClick={lambda { onOpen(t.id) }}
    >
        <span
            className="pointer-events-none absolute inset-0 z-30 hidden outline-2 -outline-offset-2 outline-ring outline-solid group-focus-visible:block"
            aria-hidden="true"
        />
        <LabelCell
            className="flex h-full items-center gap-2 group-hover:bg-[linear-gradient(var(--bg-hover),var(--bg-hover))]"
        ><span className="truncate text-ui font-medium">{t.title}</span></LabelCell>
        <span className="relative h-full flex-1 group-hover:bg-bg-hover">
            {
                if win["showToday"] {
                    <TodayMark key="today" left={win["todayLeft"]} />
                }
            }
            <RoadmapBar
                first={first}
                last={today if late and last < today else last}
                win={win}
                text={words}
                due={last}
                late={late}
                done={t.status == "Done"}
                blocked={blocked}
            />
        </span>
    </button>;
}
