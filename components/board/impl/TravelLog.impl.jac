impl clockOf(d: any) -> str {
    return str(d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}));
}

impl stampOf(row: LogEntry, today: str) -> str {
    if not row.at {
        return prettyDay(row.date);
    }
    d = new(Date, row.at);
    if isNaN(d.getTime()) {
        return prettyDay(row.date);
    }
    local = new(Date, d.getTime() - d.getTimezoneOffset() * 60000);
    day = local.toISOString()[:10];
    ago = daysUntil(day, today);
    if ago == 0 {
        return "Today, " + clockOf(d);
    }
    if ago == -1 {
        return "Yesterday, " + clockOf(d);
    }
    if ago > -7 {
        return DAY_SHORT[int(d.getDay())] + ", " + clockOf(d);
    }
    if day[:4] != today[:4] {
        return prettyDay(day) + ", " + day[:4];
    }
    return prettyDay(day) + ", " + clockOf(d);
}

impl exactOf(row: LogEntry) -> str {
    d = new(Date, (row.at or (row.date + "T00:00:00")));
    if isNaN(d.getTime()) {
        return row.at or row.date;
    }
    if not row.at {
        return str(d.toLocaleDateString([], {"dateStyle": "full"}));
    }
    return str(d.toLocaleString([], {"dateStyle": "full", "timeStyle": "medium"}));
}

impl byStamp(row: LogEntry) -> str {
    return row.at or row.date;
}

impl TravelLog(taskId: str, since: str = "", refreshKey: str = "") -> JsxElement {
    has rows: list[LogEntry] = [];

    async can with (taskId, refreshKey) entry {
        today = todayIso();
        now = new(Date, today + "T00:00:00").getTime();
        base = now - FALLBACK_DAYS * 86400000;
        if len(since) >= 10 {
            base = new(Date, since[:10] + "T00:00:00").getTime();
        }
        start = new(Date, base - 86400000).toISOString()[:10];
        until = new(Date, now + 2 * 86400000).toISOString()[:10];
        try {
            result = await (
                root spawn ListLogEntries(
                    from_date=start, to_date=until, task_id=taskId, page_size=200
                )
            );
            page: LogPage | None = result.reports[0] if result.reports else None;
            got: list[LogEntry] = page.rows if page else [];
            ordered = sorted(got, key=byStamp, reverse=True);
            rows = ordered;
        } except Exception as e {
            rows = [];
        }
    }

    today = todayIso();
    return <section className="grid" hidden={len(rows) == 0} aria-label="Travel">
        <h3 className="flex min-h-8 items-center text-ui font-semibold">Travel</h3>
        <ol>
            {
                for row in rows {
                    <li
                        key={jid(row)}
                        className="grid grid-cols-[1rem_minmax(0,1fr)_auto] items-start gap-x-3 py-1 text-ui"
                    >
                        <span
                            aria-hidden="true"
                            className="flex h-[18px] items-center justify-center"
                        >
                            <span
                                className="size-[7px] rounded-full bg-text-tertiary"
                            />
                        </span>
                        <span className="min-w-0 break-words">
                            {row.activity}
                            {
                                if row.notes {
                                    <span key="note" className="text-muted-foreground">
                                        {" · " + row.notes}
                                    </span>
                                }
                            }
                        </span>
                        <time
                            className="num pt-px text-meta whitespace-nowrap text-subtle"
                            dateTime={row.at or row.date}
                            title={exactOf(row)}
                        >{stampOf(row, today)}</time>
                    </li>
                }
            }
        </ol>
    </section>;
}
