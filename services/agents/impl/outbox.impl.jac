impl plan_post(
    holder: Root, run: AgentRun, t: Task, moved_from: str, moved_to: str, after: str, comment: bool
) {
    if not on_its_own(holder, t) or not valid_full_name(t.gh_repo) {
        return;
    }
    onto = resolve(moved_to) if moved_to else None;
    labelled = bool(moved_from and moved_to) and repo_policy(holder, t.gh_repo, "label_sync");
    wanted = RunPost(
        comment=comment and (t.gh_issue_number > 0 or t.pr_number > 0),
        moved_from=moved_from if labelled else "",
        moved_to=moved_to if labelled else "",
        close=isinstance(onto, WorkflowStep)
            and onto.kind == "done"
            and t.gh_issue_number > 0
            and t.gh_issue_state != "closed",
        after=after,
    );
    if wanted.comment or wanted.moved_to or wanted.close {
        run.post = wanted;
        run.posting = DUE;
    }
}

impl due_posts(holder: Root) -> list[AgentRun] {
    found: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        found.extend([box --> [?:AgentRun, posting == "due"]]);
    }
    found.sort(key=lambda (r: AgentRun) { r.finished_at + jid(r) });
    first: list[AgentRun] = [];
    seen: list[str] = [];
    for r in found {
        if r.task_id not in seen {
            seen.append(r.task_id);
            first.append(r);
        }
    }
    return first;
}

impl verdict_comment(holder: Root, run: AgentRun, after: str) -> str {
    at = resolve(run.step_id) if run.step_id else None;
    mine = isinstance(at, WorkflowStep) and owned(holder, at);
    step = at.name if mine else "its step";
    owner = at.owner.strip() if mine and at.owner else "";
    who = owner if owner and owner.lower() != "anyone" else "Flowline's agent";
    return "### "
        + who
        + " on "
        + step
        + ": `"
        + run.verdict
        + "`\n\n"
        + (run.verdict_note.strip() or "No comment.")
        + "\n\n<sub>Flowline · "
        + after
        + "</sub>";
}

impl post_ask(holder: Root, run: AgentRun, t: Task) -> dict[str, any] {
    installation = 0;
    for c in [holder --> [?:GithubConnection]] {
        if c.installation_id != 0 and c.status != "invalid" {
            installation = c.installation_id;
        }
    }
    p: RunPost = run.post;
    number = t.gh_issue_number if t.gh_issue_number > 0 else t.pr_number;
    labels: list[list[any]] = [];
    if p.moved_to {
        for w in label_writes(holder, t, p.moved_from, p.moved_to, "") {
            labels.append([
                w[0],
                w[1],
                w[2] == "add",
                t.pr_number if w[1] == "pr" else t.gh_issue_number,
            ]);
        }
    }
    return {
        "installation": installation,
        "repo": t.gh_repo,
        "number": number,
        "body": verdict_comment(holder, run, p.after) if p.comment and number > 0 else "",
        "labels": labels,
        "close": t.gh_issue_number if p.close and t.gh_issue_state != "closed" else 0,
    };
}

impl post_due(news: dict[str, any], tries: int) -> bool {
    gap = POST_WAITS[min(tries, len(POST_WAITS)) - 1] if tries else 0;
    return time.monotonic() - float(news.get("at") or 0.0) >= gap;
}

impl brief(result: dict[str, any]) -> dict[str, any] {
    data: any = result.get("data");
    return {
        "ok": bool(result.get("ok")),
        "status": int(result.get("status") or 0),
        "error": str(result.get("error") or ""),
        "updated_at": str(data.get("updated_at") or "") if isinstance(data, dict) else "",
    };
}

impl again(got: dict[str, any]) -> bool {
    status = int(got.get("status") or 0);
    return status == 0 or status >= 500 or got.get("error") == "rate_limited";
}

impl part_state(got: dict[str, any], last: bool) -> str {
    if got.get("ok") {
        return "done";
    }
    if last or (got and not again(got)) {
        return "lost";
    }
    return "again";
}

impl failed_words(got: dict[str, any]) -> str {
    status = int(got.get("status") or 0);
    if got.get("error") == "no_token" {
        return "GitHub did not give a token";
    }
    if got.get("error") == "rate_limited" {
        return "GitHub's rate limit was reached";
    }
    if status > 0 {
        return "GitHub answered " + str(status);
    }
    return "GitHub could not be reached";
}

impl end_post(holder: Root, run: AgentRun, t: Task, said: list[str], now: str) {
    p: RunPost = run.post;
    run.post = RunPost(after=p.after, tries=p.tries, said=said);
    run.posting = "";
    if said {
        record_task_event(holder, t, "GitHub · " + " · ".join(said), now);
    }
}

impl keep_post(holder: Root, run: AgentRun, t: Task, news: dict[str, any], now: str) -> bool {
    p: RunPost = run.post;
    ask: dict[str, any] = news.get("ask") or {};
    last = p.tries + 1 >= POST_TRIES;
    said: list[str] = list(p.said);
    comment = p.comment;
    moved_to = p.moved_to;
    close = p.close;
    seen: list[dict[str, any]] = [];
    if comment and ask.get("body") {
        got: dict[str, any] = news.get("comment") or {};
        state = part_state(got, last);
        if state == "done" {
            said.append("commented on " + str(ask["repo"]) + " #" + str(ask["number"]));
        } elif state == "lost" {
            said.append("not commented: " + failed_words(got));
        }
        comment = state == "again";
        seen.append(got);
    }
    if moved_to and ask.get("labels") {
        rows: list[list[any]] = news.get("labels") or [];
        missed: dict[str, any] = {};
        for row in rows {
            put: dict[str, any] = row[3];
            if put.get("ok") {
                named = str(row[0]);
                if row[1] == "pr" {
                    t.pr_labels = shift_label(t.pr_labels, named, bool(row[2]));
                } else {
                    t.gh_labels = shift_label(t.gh_labels, named, bool(row[2]));
                }
                said.append(("labelled " if row[2] else "removed ") + named);
            } elif not missed {
                missed = put;
            }
            seen.append(put);
        }
        whole = not missed and len(rows) == len(ask["labels"]);
        state = "done" if whole else part_state(missed, last);
        if state == "lost" {
            said.append("labels not written: " + failed_words(missed));
        }
        moved_to = p.moved_to if state == "again" else "";
    }
    if close and ask.get("close") {
        shut: dict[str, any] = news.get("close") or {};
        state = part_state(shut, last);
        if state == "done" {
            t.gh_issue_state = "closed";
            if shut["updated_at"] > t.gh_updated_at {
                t.gh_updated_at = shut["updated_at"];
            }
            t.gh_synced_at = now;
            said.append("closed " + str(ask["repo"]) + " #" + str(ask["close"]));
        } elif state == "lost" {
            said.append("not closed: " + failed_words(shut));
        }
        close = state == "again";
        seen.append(shut);
    }
    for c in [holder --> [?:GithubConnection]] {
        for answer in seen {
            if answer.get("error") == "unauthorized" {
                write_failed(c, answer, "GitHub writes of run " + jid(run) + " skipped");
            }
        }
    }
    if not (comment or moved_to or close) {
        end_post(holder, run, t, said, now);
        return False;
    }
    run.post = RunPost(
        comment=comment,
        moved_from=p.moved_from,
        moved_to=moved_to,
        close=close,
        after=p.after,
        tries=p.tries + 1,
        said=said,
    );
    return True;
}

impl tend_posts(holder: Root, runs: list[AgentRun], now: str) -> dict[str, any] {
    sent: dict[str, any] = {"wrote": False, "asks": {}, "kept": [], "forget": []};
    for run in runs {
        name = jid(run);
        t = resolve(run.task_id);
        if not isinstance(t, Task) or not owned(holder, t) {
            run.posting = "";
            sent["wrote"] = True;
            sent["forget"].append(name);
            continue;
        }
        news: dict[str, any] = {};
        with sending {
            news = dict(posts.get(name, {}));
        }
        state = str(news.get("state") or "");
        p: RunPost = run.post;
        if state == "asked" or (state == "kept" and not post_due(news, p.tries)) {
            continue;
        }
        sent["wrote"] = True;
        if state == "sent" {
            sent["kept" if keep_post(holder, run, t, news, now) else "forget"].append(name);
            continue;
        }
        ask = post_ask(holder, run, t);
        if not ask["installation"] {
            end_post(holder, run, t, p.said + ["not written: GitHub is not connected"], now);
            sent["forget"].append(name);
        } elif not (ask["body"] or ask["labels"] or ask["close"]) {
            end_post(holder, run, t, p.said, now);
            sent["forget"].append(name);
        } else {
            run.post = RunPost(
                comment=bool(ask["body"]),
                moved_from=p.moved_from,
                moved_to=p.moved_to if ask["labels"] else "",
                close=bool(ask["close"]),
                after=p.after,
                tries=p.tries,
                said=p.said,
            );
            sent["asks"][name] = ask;
        }
    }
    return sent;
}

impl start_posts(sent: dict[str, any]) {
    asks: dict[str, dict[str, any]] = sent["asks"];
    with sending {
        for name in sent["forget"] {
            posts.pop(name, None);
        }
        for name in sent["kept"] {
            posts[name] = {"state": "kept", "at": time.monotonic()};
        }
        for name in asks {
            posts[name] = {"state": "asked"};
        }
    }
    for name in asks {
        threading.Thread(
            target=send_post, args=(name, asks[name]), name="github-post", daemon=True
        ).start();
    }
}

impl send_post(name: str, ask: dict[str, any]) {
    got: dict[str, any] = {"state": "sent", "ask": ask, "labels": []};
    try {
        token = installation_token(int(ask["installation"]));
        repo = str(ask["repo"]);
        if not token {
            nothing = {"ok": False, "status": 0, "error": "no_token", "updated_at": ""};
            got["comment"] = nothing;
            got["close"] = nothing;
            got["labels"] = [[w[0], w[1], w[2], nothing] for w in ask["labels"]];
        } else {
            if ask["body"] {
                got["comment"] = brief(
                    post_comment(token, repo, int(ask["number"]), str(ask["body"]))
                );
            }
            for w in ask["labels"] {
                got["labels"].append([
                    w[0],
                    w[1],
                    w[2],
                    brief(put_label(token, repo, int(w[3]), str(w[0]), bool(w[2]))),
                ]);
            }
            if ask["close"] {
                got["close"] = brief(set_issue_state(token, repo, int(ask["close"]), "closed"));
            }
        }
    } except Exception as e {
        log.warning("GitHub writes of run " + name + " raised " + type(e).__name__);
    }
    with sending {
        if name in posts {
            posts[name] = got;
        }
    }
}
