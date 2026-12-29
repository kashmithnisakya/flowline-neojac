impl sent_text(said: dict[str, any], key: str, most: int, held: str = "") -> str {
    value = said.get(key);
    return value[:most] if isinstance(value, str) else held;
}

impl good_events(sent: any) -> bool {
    if not isinstance(sent, list) {
        return False;
    }
    for e in sent {
        if not isinstance(e, dict) or not sent_text(e, "kind", 1) {
            return False;
        }
        seq = e.get("seq");
        if not isinstance(seq, int)
            or isinstance(seq, bool)
            or not 0 < seq <= EVENT_SEQ_MAX
        {
            return False;
        }
    }
    return True;
}

impl store_events(run: AgentRun | ChatSession, sent: list[dict[str, any]], most: int) {
    fresh = [e for e in sent if int(e["seq"]) > run.seq];
    if not fresh {
        return;
    }
    fresh.sort(key=lambda (e: dict[str, any]) -> int { int(e["seq"]) });
    now_on = run.attempts;
    held: dict[str, RunEvent] = {};
    kept = [run --> [?:RunEvent, attempt == now_on]];
    count = len(kept);
    for row in kept {
        if row.kind == "plan" or (row.kind == "step" and row.ref) {
            held[row.kind + ":" + row.ref] = row;
        }
    }
    stamp = now_iso();
    for e in fresh {
        seq = int(e["seq"]);
        if seq <= run.seq {
            continue;
        }
        kind = sent_text(e, "kind", EVENT_TEXT["kind"]);
        ref = sent_text(e, "ref", EVENT_TEXT["ref"]);
        spot = kind + ":" + ref;
        row = held.get(spot);
        if row is None and count >= most + (NOTICES_PAST if kind == "notice" else 0) {
            run.seq = seq;
            continue;
        }
        if row is None {
            count += 1;
            row = RunEvent(
                seq=seq, first_seq=seq, attempt=now_on, kind=kind, ref=ref, at=stamp
            );
            run ++> row;
            if kind == "plan" or (kind == "step" and ref) {
                held[spot] = row;
            }
        }
        row.seq = seq;
        row.tool = sent_text(e, "tool", EVENT_TEXT["tool"], row.tool);
        row.status = sent_text(e, "status", EVENT_TEXT["status"], row.status);
        row.title = sent_text(e, "title", EVENT_TEXT["title"], row.title);
        row.path = sent_text(e, "path", EVENT_TEXT["path"], row.path);
        row.body = sent_text(e, "body", RUN_LIMITS["diff_bytes"], row.body);
        run.seq = seq;
    }
}

impl ListRunEvents.read with AgentRun entry {
    (_, size, _, _) = page_bounds(1, self.page_size, EVENTS_PAGE, EVENTS_PAGE_MAX);
    found = events_of(here, self.after);
    rows = [run_event_view(e) for e in found[:size]];
    report encode(
        RunEventPage(
            rows=rows,
            last_seq=rows[-1].seq if rows else self.after,
            has_more=len(found) > size,
        ),
    );
    disengage;
}
