impl weekday(iso: str) -> str {
    return WEEKDAYS[(dayNumber(iso) + 3) % 7];
}

impl endWord(iso: str, today: str, near: bool) -> str {
    gap = dayNumber(iso) - dayNumber(today);
    if gap == 0 {
        return "today";
    }
    if gap == 1 {
        return "tomorrow";
    }
    return weekday(iso) if near else weekday(iso) + ", " + prettyDay(iso);
}

impl bothEnds(first: str, last: str) -> str {
    tail = str(int(last[8:10])) if last[:7] == first[:7] else prettyDay(last);
    return prettyDay(first) + " to " + tail;
}

impl weekDates(monday: str) -> str {
    return bothEnds(monday, shiftIso(monday, 6));
}

impl weekTitle(monday: str, today: str) -> str {
    gap = (dayNumber(monday) - dayNumber(mondayOf(today))) // 7;
    if gap == 0 {
        return "This week";
    }
    if gap == 1 {
        return "Next week";
    }
    return "Last week" if gap == -1 else "";
}

impl whenOf(first: str, last: str, part: str, week: str, today: str) -> str {
    if part == LATER_KEY {
        return "Until " + prettyDay(last) if first <= today else bothEnds(first, last);
    }
    end = endWord(last, today, week == mondayOf(today));
    if first == last {
        return end[:1].upper() + end[1:];
    }
    if first >= week {
        return ("Today" if first == today else weekday(first)) + " to " + end;
    }
    return "Until " + end if first <= today else bothEnds(first, last);
}

impl partOf(
    key: str, rows: list[dict[str, any]], lastDay: str, today: str
) -> dict[str, any] {
    rows.sort(key=lambda (it: dict[str, any]) { it["at"] });
    title = "Past due" if key == LATE_KEY else "Later";
    dates = "" if key == LATE_KEY else "after " + prettyDay(lastDay);
    if key != LATE_KEY and key != LATER_KEY {
        title = weekTitle(key, today) or weekDates(key);
        dates = weekDates(key) if title != weekDates(key) else "";
    }
    return {"key": key, "title": title, "dates": dates, "items": rows};
}

impl partsOf(
    groups: list[dict[str, any]], fromDate: str, weeks: int, today: str
) -> list[dict[str, any]] {
    lastDay = shiftIso(fromDate, weeks * 7 - 1);
    thisWeek = mondayOf(today);
    held: dict[str, list[dict[str, any]]] = {};
    ahead: list[str] = [shiftIso(fromDate, 7 * i) for i in range(weeks)];
    ahead = [wk for wk in ahead if wk >= thisWeek];
    behind: list[str] = [];
    for g in groups {
        members: list[dict[str, any]] = g["items"];
        for it in members {
            task: TaskRow = it["t"];
            ends: str = it["last"];
            where = mondayOf(ends);
            bar = where;
            at = ends + it["first"];
            if dueTone(task.due_date, task.status, today) == "overdue" {
                where = LATE_KEY;
                bar = mondayOf(task.due_date[:10]);
                at = task.due_date[:10] + at;
            } elif ends > lastDay {
                where = LATER_KEY;
                bar = mondayOf(lastDay);
            } elif where < thisWeek and where not in behind {
                behind.append(where);
            } elif where >= thisWeek and where not in ahead {
                ahead.append(where);
            }
            if where not in held {
                held[where] = [];
            }
            held[where].append({
                "t": task,
                "first": it["first"],
                "last": ends,
                "color": g["color"],
                "kind": g["kind"],
                "step": g["name"],
                "stepKey": g["key"],
                "part": where,
                "week": bar,
                "at": at,
                "lead": False,
            });
        }
    }
    ahead.sort(key=lambda (wk: str) { wk });
    behind.sort(key=lambda (wk: str) { wk });
    order: list[str] = [LATE_KEY] + ahead + [LATER_KEY];
    for i in range(len(behind)) {
        order.append(behind[len(behind) - 1 - i]);
    }
    out: list[dict[str, any]] = [];
    led: list[str] = [];
    for key in order {
        rows: list[dict[str, any]] = held[key] if key in held else [];
        if len(rows) > 0 or (key != LATE_KEY and key != LATER_KEY) {
            part = partOf(key, rows, lastDay, today);
            for row in rows {
                if row["stepKey"] not in led {
                    led.append(row["stepKey"]);
                    row["lead"] = True;
                }
            }
            out.append(part);
        }
    }
    return out;
}
