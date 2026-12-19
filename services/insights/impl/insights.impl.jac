impl _days_between(earlier: str, later: str) -> int {
    if len(earlier) < 10 or len(later) < 10 {
        return 0;
    }
    gap = _ordinal(later) - _ordinal(earlier);
    return gap if gap > 0 else 0;
}

impl _ordinal(iso: str) -> int {
    y = int(iso[0:4]);
    m = int(iso[5:7]);
    d = int(iso[8:10]);
    return y * 365 + m * 31 + d;
}

impl _today -> str {
    return now_iso()[:10];
}

impl _reasons_between(
    holder: Root, open: list[Task], since: str, until: str
) -> dict[str, tuple[str, str]] {
    out: dict[str, tuple[str, str]] = {};
    for t in open {
        if t.status != "Blocked" {
            continue;
        }
        reason = "";
        when = "";
        for row in blocked_lines(holder, jid(t), since, until) {
            stamp = row.at or row.date;
            if stamp >= when {
                reason = row.notes;
                when = stamp;
            }
        }
        out[jid(t)] = (reason, when);
    }
    return out;
}

impl _blocked_items(
    open: list[Task], names: TaskNames, reasons: dict[str, tuple[str, str]]
) -> list[BlockedItem] {
    stuck = [t for t in open if t.status == "Blocked"];
    stuck.sort(key=lambda (t: Task) { jid(t) });
    order_attention(stuck);
    rows: list[BlockedItem] = [];
    for t in stuck {
        (reason, since) = reasons[jid(t)] if jid(t) in reasons else ("", "");
        rows.append(
            BlockedItem(
                task_id=jid(t),
                title=t.title,
                project=names.project_of(t),
                reason=reason or t.notes,
                since=since[:10] if since else t.updated_at[:10],
            ),
        );
    }
    return rows;
}

impl _review_items(open: list[Task], names: TaskNames, today: str) -> list[ReviewItem] {
    rows: list[ReviewItem] = [];
    for t in open {
        if t.status != "Review" {
            continue;
        }
        rows.append(
            ReviewItem(
                task_id=jid(t),
                title=t.title,
                project=names.project_of(t),
                review_due=t.review_due,
                pr_link=t.pr_link,
                waiting_days=_days_between(t.updated_at[:10], today),
            ),
        );
    }
    rows.sort(key=lambda (r: ReviewItem) { -r.waiting_days });
    return rows;
}

impl _aging_items(open: list[Task], names: TaskNames, today: str) -> list[AgingItem] {
    rows: list[AgingItem] = [];
    for t in open {
        idle = _days_between(t.updated_at[:10], today);
        if idle >= STALE_AFTER_DAYS {
            rows.append(
                AgingItem(
                    task_id=jid(t),
                    title=t.title,
                    project=names.project_of(t),
                    status=t.status,
                    idle_days=idle,
                ),
            );
        }
    }
    rows.sort(key=lambda (a: AgingItem) { -a.idle_days });
    return rows;
}

impl OverviewSnapshot.build with Root entry {
    ensure_tallies(here);
    ensure_history(here);
    today = _today();
    open = open_tasks(here);
    week_done = done_since(here, week_of(self.monday));
    names = task_names(here);
    flagged = [t for t in open if needs_attention(t, today)];
    flagged.sort(key=lambda (t: Task) { jid(t) });
    order_attention(flagged);
    projects = projects_of(here);
    projects.sort(key=lambda (p: Project) { p.name });
    cap = self.attention_size;
    report OverviewData(
        counts=task_totals(here, open, week_done, self.monday),
        logs=log_totals(here, self.monday),
        attention=rows_from(names, flagged[:cap]),
        attention_total=len(flagged),
        projects=projects,
        review_queue=_review_items(open, names, today)[:cap],
        aging=_aging_items(open, names, today)[:cap],
        blocked=_blocked_items(
            open, names, _reasons_between(here, open, self.from_date or today, today)
        )[:cap],
    );
}
