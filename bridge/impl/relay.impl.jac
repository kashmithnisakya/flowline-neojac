impl Relay.hide(text: str) -> str {
    for secret in self.secrets {
        text = text.replace(secret, HIDDEN);
    }
    return text;
}

impl Relay.add(event: dict[str, str]) {
    clean: dict[str, any] = {k: self.hide(v) for (k, v) in event.items()};
    ref = clean.get("ref", "");
    if clean["kind"] == "plan" or (clean["kind"] == "step" and ref) {
        for held in self.waiting {
            if held["seq"] > self.sent
                and held["kind"] == clean["kind"]
                and held.get("ref", "") == ref
            {
                held.update(clean);
                return;
            }
        }
    }
    if self.made > self.most and clean["kind"] != "notice" {
        return;
    }
    if self.made == self.most and clean["kind"] != "notice" {
        clean = {
            "kind": "notice",
            "title": "Too many steps to show. The rest is left out.",
        };
    }
    self.made += 1;
    self.seq += 1;
    clean["seq"] = self.seq;
    self.waiting.append(clean);
}

impl Relay.notice(title: str) {
    self.end_words();
    self.add({"kind": "notice", "title": title});
}

impl Relay.refused(ref: str, why: str) {
    self.add({"kind": "step", "ref": ref, "body": "Refused: " + why});
}

impl Relay.allowed(ref: str) {
    self.add({"kind": "step", "ref": ref, "body": ALLOWED});
}

impl Relay.ask_of(
    step: dict[str, any], offered: list[dict[str, str]], most: int
) -> dict[str, any] {
    return {
        "ref": str(step.get("toolCallId") or ""),
        "tool": str(step.get("kind") or "other"),
        "title": self.hide(str(step.get("title") or ""))[:ASK_TITLE],
        "body": self.hide(ask_body(step, self.folder))[:most],
        "options": [{**o, "name": self.hide(o["name"])} for o in offered],
    };
}

impl ask_body(step: dict[str, any], folder: str) -> str {
    parts: list[str] = [];
    content = step.get("content");
    for item in content if isinstance(content, list) else [] {
        if isinstance(item, dict) and item.get("type") == "diff" {
            path = str(item.get("path") or "");
            inside = folder + os.sep;
            shown = path[len(inside):] if path.startswith(inside) else path;
            old = item.get("oldText");
            new = item.get("newText");
            lines = ["--- " + shown, "+++ " + shown];
            lines.extend([
                "-" + row
                for row in (old if isinstance(old, str) else "").splitlines()
            ]);
            lines.extend([
                "+" + row
                for row in (new if isinstance(new, str) else "").splitlines()
            ]);
            parts.append("\n".join(lines));
        }
    }
    if not parts {
        command = command_of(step);
        if command {
            parts.append(command);
        }
    }
    return "\n".join(parts);
}

impl Relay.hear(update: dict[str, any]) {
    kind = update.get("sessionUpdate");
    if kind == "agent_message_chunk" {
        self.hear_words(update);
    } elif kind == "tool_call" or kind == "tool_call_update" {
        self.hear_step(update);
    } elif kind == "plan" {
        self.hear_plan(update);
    } elif kind == "usage_update" {
        for key in ["used", "size", "cost"] {
            if update.get(key) is not None {
                self.usage[key] = update[key];
            }
        }
    }
}

impl Relay.hear_words(update: dict[str, any]) {
    content = update.get("content");
    text = content.get("text") if isinstance(content, dict) else None;
    if not isinstance(text, str) or not text {
        return;
    }
    ref = str(update.get("messageId") or "");
    if self.talking and ref != self.words_ref {
        self.end_words();
    }
    if not self.talking {
        self.talking = True;
        self.words_ref = ref;
        self.summary = "";
    }
    if not self.words {
        self.words_since = time.monotonic();
    }
    self.words += text;
    self.summary = (self.summary + text)[:SUMMARY_CHARS];
    while len(self.words) > MESSAGE_CHARS {
        self.pass_words(False);
    }
}

impl Relay.hear_step(update: dict[str, any]) {
    ref = update.get("toolCallId");
    if not isinstance(ref, str) or not ref {
        return;
    }
    if ref not in self.stepped {
        self.stepped[ref] = True;
        self.steps += 1;
        self.usage["steps"] = self.steps;
    }
    self.end_words();
    event: dict[str, str] = {"kind": "step", "ref": ref};
    for (theirs, ours) in [("kind", "tool"), ("status", "status"), ("title", "title")] {
        value = update.get(theirs);
        if isinstance(value, str) and value {
            event[ours] = value;
        }
    }
    places = update.get("locations");
    if isinstance(places, list) and places and isinstance(places[0], dict) {
        path = str(places[0].get("path") or "");
        inside = self.folder + os.sep;
        if path {
            event["path"] = path[len(inside):] if path.startswith(inside) else path;
        }
    }
    if update.get("sessionUpdate") == "tool_call" and "status" not in event {
        event["status"] = "pending";
    }
    if len(event) > 2 {
        self.add(event);
    }
}

impl Relay.hear_plan(update: dict[str, any]) {
    entries = update.get("entries");
    if not isinstance(entries, list) {
        return;
    }
    self.end_words();
    rows = [
        {
            "text": str(e.get("content") or ""),
            "status": str(e.get("status") or "pending"),
        }
        for e in entries
        if isinstance(e, dict)
    ];
    self.add({"kind": "plan", "body": json.dumps(rows)});
}

impl Relay.pass_words(all_of_it: bool) {
    part = self.words[:MESSAGE_CHARS];
    if not all_of_it or len(self.words) > MESSAGE_CHARS {
        cut = max(part.rfind("\n"), part.rfind(" ")) + 1;
        part = part[:cut] if cut > 0 else part;
    }
    self.words = self.words[len(part):];
    self.words_since = time.monotonic();
    if part.strip() {
        self.add({"kind": "message", "ref": self.words_ref, "body": part});
    }
}

impl Relay.end_words {
    while self.words {
        self.pass_words(True);
    }
    self.talking = False;
}

impl Relay.batch(most: int) -> list[dict[str, any]] {
    if self.words and time.monotonic() - self.words_since >= MESSAGE_SECONDS {
        self.pass_words(False);
    }
    going = self.waiting[:most];
    if going {
        self.sent = max(self.sent, going[-1]["seq"]);
    }
    return going;
}

impl Relay.stored(seq: int) {
    self.waiting = [e for e in self.waiting if e["seq"] > seq];
}
