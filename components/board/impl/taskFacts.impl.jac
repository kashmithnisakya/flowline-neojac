impl dueWords(iso: str, status: str, today: str) -> str {
    if len(iso) < 10 or status == "Done" {
        return "";
    }
    diff = daysUntil(iso, today);
    if diff < 0 {
        late = 0 - diff;
        return str(late) + (" day late" if late == 1 else " days late");
    }
    if diff == 0 {
        return "Today";
    }
    if diff == 1 {
        return "Tomorrow";
    }
    if diff < 7 {
        d = new(Date, iso[:10] + "T00:00:00");
        return WEEKDAY[int(d.getDay())];
    }
    return prettyDay(iso);
}

impl dateFact(t: TaskRow, today: str) -> str {
    if t.status == "Done" {
        return ("Done " + prettyDay(t.done_at)) if len(t.done_at) >= 10 else "Done";
    }
    due = dueWords(t.due_date, t.status, today);
    return due or "No date";
}

impl leadNote(notes: str, anyLine: bool) -> str {
    first = (notes.strip() if notes else "").split("\n")[0].strip();
    stamped = first.startswith("**") and len(first) > 15 and first[12:15] == ":**";
    if not first or (not stamped and not anyLine) {
        return "";
    }
    if stamped {
        first = first[15:].strip();
    }
    first = first.replace("**", "").replace("`", "");
    while len(first) > 0 and first[0] in "#- " {
        first = first[1:];
    }
    return first.strip();
}

impl isLate(t: TaskRow, today: str) -> bool {
    return dueTone(t.due_date, t.status, today) == "overdue";
}

impl alertLine(t: TaskRow, today: str) -> str {
    if t.status == "Blocked" {
        return leadNote(t.note_lead, True);
    }
    if isLate(t, today) {
        return leadNote(t.note_lead, False);
    }
    return "";
}
