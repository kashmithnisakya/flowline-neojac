impl changeNote(now: int, before: int) -> str {
    if now == before {
        return "same as last week";
    }
    return ("up " if now > before else "down ")
        + str(abs(now - before))
        + " on last week";
}

impl dataFrom(history: any) -> int {
    count = len(history.scope) if history else 0;
    for i in range(count) {
        if history.scope[i] > 0 {
            return i;
        }
    }
    return count;
}

impl fromWeek(series: list[int], start: int) -> list[int] {
    return [v for (i, v) in enumerate(series) if i >= start];
}

impl firstWeek(history: any) -> bool {
    count = len(history.scope) if history else 0;
    return count >= 2 and history.scope[count - 2] == 0;
}

impl lastWeeks(series: list[int], now: int) -> list[int] {
    count = len(series);
    weeks: list[int] = [];
    for i in range(count - 1) {
        if i >= count - SPARK_WEEKS {
            weeks.append(series[i]);
        }
    }
    weeks.append(now);
    return weeks;
}

impl weeksLabel(what: str, weeks: list[int]) -> str {
    return what
        + ", last "
        + str(len(weeks))
        + " weeks, oldest first: "
        + ", ".join([str(v) for v in weeks]);
}

impl daysLate(rows: list[TaskRow], today: str) -> int {
    worst = 0;
    for t in rows {
        if t.status == "Done" or len(t.due_date) < 10 or t.due_date >= today {
            continue;
        }
        behind = daysUntil(today, t.due_date);
        if behind > worst {
            worst = behind;
        }
    }
    return worst;
}

impl plainFigure(label: str, value: str, waiting: bool) -> dict[str, any] {
    return {
        "label": label,
        "value": value,
        "alarm": False,
        "note": "",
        "noteAlarm": False,
        "hint": "",
        "weeks": [],
        "weeksLabel": "",
        "pending": waiting,
    };
}

impl withTrend(
    row: dict[str, any], now: int, series: list[int], what: str, weekly: bool
) -> dict[str, any] {
    before = series[len(series) - 2];
    weeks = lastWeeks(series, now);
    moved = {**row};
    moved["note"] = changeNote(now, before);
    moved["hint"] = str(now) + " now, " + str(before) + " at the end of last week";
    if weekly {
        moved["hint"] = str(now)
            + " so far this week, "
            + str(before)
            + " in all of last week";
    }
    moved["weeks"] = weeks;
    moved["weeksLabel"] = weeksLabel(what, weeks);
    return moved;
}

impl lateFigure(overdue: int, late: int, dueState: str) -> dict[str, any] {
    row = plainFigure("Overdue", str(overdue), overdue > 0 and dueState == "pending");
    row["alarm"] = overdue > 0;
    if overdue == 0 {
        row["note"] = "nothing is late";
    } elif dueState == "ok" and late > 0 {
        row["note"] = "oldest is "
            + str(late)
            + (" day late" if late == 1 else " days late");
        row["noteAlarm"] = True;
    }
    return row;
}

impl figureRows(
    done: int,
    added: int,
    addedFailed: bool,
    openNow: int,
    history: any,
    loading: bool,
    late: dict[str, any],
) -> list[dict[str, any]] {
    count = len(history.scope) if history else 0;
    known = count >= 2;
    waiting = loading and not known;
    doneRow = plainFigure("Done this week", str(done), waiting);
    addedRow = plainFigure(
        "Added this week",
        str(added) if added >= 0 else ("-" if addedFailed else "…"),
        waiting,
    );
    openRow = plainFigure("Open", str(openNow), waiting);
    if known and not firstWeek(history) {
        start = dataFrom(history);
        stock = [history.scope[i] - history.done[i] for i in range(count)];
        doneRow = withTrend(
            doneRow, done, fromWeek(history.finished, start), "Done per week", True
        );
        if added >= 0 {
            addedRow = withTrend(
                addedRow, added, fromWeek(history.added, start), "Added per week", True
            );
        }
        openRow = withTrend(
            openRow, openNow, fromWeek(stock, start), "Open at each week's end", False
        );
    }
    return [doneRow, addedRow, openRow, late];
}
