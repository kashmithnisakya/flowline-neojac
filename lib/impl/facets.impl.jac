impl begins(word: str, said: str) -> bool {
    return len(said) > 0 and word[:len(said)] == said;
}

impl dueIs(t: TaskRow, due: str, today: str) -> bool {
    if due == "none" {
        return len(t.due_date) < 10;
    }
    if len(t.due_date) < 10 {
        return False;
    }
    if due == "overdue" {
        return dueTone(t.due_date, t.status, today) == "overdue";
    }
    ahead = daysUntil(t.due_date, today);
    if due == "today" {
        return ahead == 0;
    }
    weekday = int((new(Date, today[:10] + "T00:00:00").getDay() + 6) % 7);
    return ahead >= 0 - weekday and ahead <= 6 - weekday;
}

impl rowHas(t: TaskRow, key: str, value: str, today: str) -> bool {
    if key == "assignee" {
        return value in t.assignee_ids;
    }
    if key == "priority" {
        return t.priority == value;
    }
    if key == "category" {
        return t.category == value;
    }
    if key == "tag" {
        return value in t.tags;
    }
    if key == "estimate" {
        return t.estimate > 0.0 if value == "yes" else t.estimate <= 0.0;
    }
    if key == "due" {
        return dueIs(t, value, today);
    }
    return True;
}

impl readQuery(query: str) -> dict[str, any] {
    words: list[str] = [];
    word = "";
    quoted = False;
    for ch in query {
        if ch == '"' {
            quoted = not quoted;
        } elif ch == " " and not quoted {
            if word {
                words.append(word);
            }
            word = "";
        } else {
            word = word + ch;
        }
    }
    if word {
        words.append(word);
    }
    plain: list[str] = [];
    typed: list[list[str]] = [];
    for w in words {
        parts = w.split(":");
        key = parts[0].lower() if len(parts) > 1 else "";
        if key in TYPED_KEYS {
            said = ":".join(parts[1:]).lower();
            if said {
                typed.append([TYPED_KEYS[key], said]);
            }
        } else {
            plain.append(w);
        }
    }
    if len(typed) == 0 and len(plain) == len(words) {
        return {"text": query.strip(), "typed": typed};
    }
    return {"text": " ".join(plain), "typed": typed};
}

impl typedOne(t: TaskRow, key: str, said: str, today: str) -> bool {
    if key == "assignee" {
        if said in NOBODY_WORDS {
            return len(t.assignee_ids) == 0;
        }
        for name in t.assignee_names {
            if said in name.lower() {
                return True;
            }
        }
        return False;
    }
    if key == "priority" {
        return begins(t.priority.lower(), said);
    }
    if key == "category" {
        return said in t.category.lower();
    }
    if key == "tag" {
        for tg in t.tags {
            if said in tg.lower() {
                return True;
            }
        }
        return False;
    }
    if key == "estimate" {
        if begins("yes", said) {
            return t.estimate > 0.0;
        }
        return begins("no", said) and t.estimate <= 0.0;
    }
    if key == "due" {
        for pair in DUE_WORDS {
            if begins(pair[0], said) {
                return dueIs(t, pair[1], today);
            }
        }
        return False;
    }
    return True;
}

impl typedHit(t: TaskRow, typed: list[list[str]], today: str) -> bool {
    for pair in typed {
        if not typedOne(t, pair[0], pair[1], today) {
            return False;
        }
    }
    return True;
}
