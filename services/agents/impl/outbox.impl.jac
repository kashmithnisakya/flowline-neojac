impl plan_post(holder: Root, run: AgentRun, t: Task, wanted: RunPost) {
    if not on_its_own(holder, t) or not valid_full_name(t.gh_repo) {
        return;
    }
    onto = resolve(wanted.moved_to) if wanted.moved_to else None;
    labelled = bool(wanted.moved_from and wanted.moved_to)
        and repo_policy(holder, t.gh_repo, "label_sync");
    review = wanted.review and open_pull_of(t, t.gh_repo) > 0;
    kept = post_with(
        wanted,
        {
            "comment": wanted.comment
                and (review or t.gh_issue_number > 0 or t.pr_number > 0),
            "review": review,
            "head": wanted.head if review else "",
            "moved_from": wanted.moved_from if labelled else "",
            "moved_to": wanted.moved_to if labelled else "",
            "close": isinstance(onto, WorkflowStep)
                and onto.kind == "done"
                and t.gh_issue_number > 0
                and t.gh_issue_state != "closed",
            "merge": wanted.merge
                and review
                and bool(wanted.head and wanted.merge_onto),
        },
    );
    if kept.comment or kept.moved_to or kept.close or kept.merge {
        run.post = kept;
        run.posting = DUE;
    }
}

impl post_with(p: RunPost, change: dict[str, any]) -> RunPost {
    return RunPost(
        comment=change.get("comment", p.comment),
        review=change.get("review", p.review),
        head=change.get("head", p.head),
        moved_from=change.get("moved_from", p.moved_from),
        moved_to=change.get("moved_to", p.moved_to),
        close=change.get("close", p.close),
        merge=change.get("merge", p.merge),
        merge_onto=change.get("merge_onto", p.merge_onto),
        checks_since=change.get("checks_since", p.checks_since),
        after=change.get("after", p.after),
        tries=change.get("tries", p.tries),
        said=change.get("said", p.said),
    );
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
    pull = open_pull_of(t, t.gh_repo);
    review = p.review and pull > 0;
    number = pull
        if review
        else (t.gh_issue_number if t.gh_issue_number > 0 else t.pr_number);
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
    merge = 0;
    off = "";
    if p.merge {
        at = resolve(run.step_id) if run.step_id else None;
        named = at.name if isinstance(at, WorkflowStep) else "its step";
        if t.step_id != run.step_id {
            off = "the task had left " + named;
        } elif not review {
            off = "the pull request is not open";
        } else {
            merge = pull;
        }
    }
    return {
        "installation": installation,
        "repo": t.gh_repo,
        "number": number,
        "review": review,
        "head": p.head if review else "",
        "body": verdict_comment(holder, run, p.after)
            if p.comment and number > 0
            else "",
        "labels": labels,
        "close": t.gh_issue_number if p.close and t.gh_issue_state != "closed" else 0,
        "merge": merge,
        "merge_off": off,
    };
}

impl post_due(news: dict[str, any]) -> bool {
    return time.monotonic() - float(news.get("at") or 0.0)
        >= float(news.get("gap") or 0.0);
}

impl brief(result: dict[str, any]) -> dict[str, any] {
    data: any = result.get("data");
    return {
        "ok": bool(result.get("ok")),
        "status": int(result.get("status") or 0),
        "error": str(result.get("error") or ""),
        "updated_at": str(data.get("updated_at") or "")
            if isinstance(data, dict)
            else "",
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

impl waited_words(seconds: int) -> str {
    if seconds >= 120 {
        return str(seconds // 60) + " minutes";
    }
    return str(seconds) + " seconds";
}

impl end_post(holder: Root, run: AgentRun, t: Task, said: list[str], now: str) {
    p: RunPost = run.post;
    run.post = RunPost(after=p.after, tries=p.tries, said=said);
    run.posting = "";
    if said {
        record_task_event(holder, t, "GitHub · " + " · ".join(said), now);
    }
}

impl keep_merge(
    holder: Root,
    run: AgentRun,
    t: Task,
    ask: dict[str, any],
    got: dict[str, any],
    last: bool,
    now: str,
) -> dict[str, any] {
    p: RunPost = run.post;
    state = str(got.get("state") or "again");
    why = str(got.get("why") or "GitHub could not be reached");
    pull = int(ask["merge"]);
    said: list[str] = [];
    out: dict[str, any] = {
        "said": said,
        "merge": False,
        "retry": False,
        "gap": 0.0,
        "checks_since": p.checks_since,
        "moved_from": "",
        "moved_to": "",
        "close": False,
    };
    if state == "merged" {
        method = str(got.get("method") or "merge");
        said.append(
            "merged "
                + str(ask["repo"])
                + " #"
                + str(pull)
                + ("" if method == "merge" else " (" + method + ")"),
        );
        if t.pr_number == pull {
            t.pr_state = "merged";
        }
        at = resolve(run.step_id) if run.step_id else None;
        onto = resolve(p.merge_onto) if p.merge_onto else None;
        if t.step_id != run.step_id
            or not isinstance(at, WorkflowStep)
            or not isinstance(onto, WorkflowStep)
            or not owned(holder, onto)
        {
            return out;
        }
        refused = onto.refusal(t.due_date, t.pr_link);
        if refused {
            said.append("stayed on " + at.name + ": " + refused);
            return out;
        }
        land_on_step(holder, t, onto, "PR merged by Flowline", now, {}, "", True);
        if repo_policy(holder, t.gh_repo, "label_sync") {
            out["moved_from"] = jid(at);
            out["moved_to"] = jid(onto);
        }
        out["close"] = onto.kind == "done"
            and t.gh_issue_number > 0
            and t.gh_issue_state != "closed";
    } elif state == "wait" {
        since = p.checks_since or now;
        if minutes_since(since) * 60.0 >= CHECKS_WAIT {
            said.append(
                "not merged: "
                    + why
                    + " in "
                    + waited_words(CHECKS_WAIT)
                    + str(got.get("hint") or ""),
            );
        } else {
            out["merge"] = True;
            out["checks_since"] = since;
            out["gap"] = float(CHECKS_POLL);
        }
    } elif state == "gone" {
        said.append("not merged by Flowline: " + why);
    } elif state == "again" and not last {
        out["merge"] = True;
        out["retry"] = True;
    } else {
        said.append("not merged: " + why);
    }
    return out;
}

impl keep_post(
    holder: Root, run: AgentRun, t: Task, news: dict[str, any], now: str
) -> float {
    p: RunPost = run.post;
    ask: dict[str, any] = news.get("ask") or {};
    last = p.tries + 1 >= POST_TRIES;
    said: list[str] = list(p.said);
    comment = p.comment;
    moved_from = p.moved_from;
    moved_to = p.moved_to;
    close = p.close;
    merge = p.merge;
    checks_since = p.checks_since;
    retry = False;
    gap = 0.0;
    seen: list[dict[str, any]] = [];
    if comment and ask.get("body") {
        got: dict[str, any] = news.get("comment") or {};
        state = part_state(got, last);
        reviewed = bool(ask.get("review"));
        if state == "done" {
            said.append(
                ("reviewed " if reviewed else "commented on ")
                    + str(ask["repo"])
                    + " #"
                    + str(ask["number"]),
            );
        } elif state == "lost" {
            said.append(
                ("not reviewed: " if reviewed else "not commented: ")
                    + failed_words(got),
            );
            if merge {
                said.append("not merged: the review was not posted");
                merge = False;
            }
        }
        comment = state == "again";
        retry = comment;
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
        retry = retry or bool(moved_to);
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
            named = str(ask["repo"]) + " #" + str(ask["close"]);
            said.append(
                named + " was already closed"
                    if shut.get("already")
                    else "closed " + named,
            );
        } elif state == "lost" {
            said.append("not closed: " + failed_words(shut));
        }
        close = state == "again";
        retry = retry or close;
        seen.append(shut);
    }
    if merge and ask.get("merge") and not comment {
        came = keep_merge(holder, run, t, ask, news.get("merge") or {}, last, now);
        said.extend(came["said"]);
        merge = came["merge"];
        checks_since = came["checks_since"];
        retry = retry or came["retry"];
        gap = came["gap"];
        if came["moved_to"] {
            moved_from = came["moved_from"];
            moved_to = came["moved_to"];
        }
        close = close or came["close"];
    }
    for c in [holder --> [?:GithubConnection]] {
        for answer in seen {
            if answer.get("error") == "unauthorized" {
                write_failed(
                    c, answer, "GitHub writes of run " + jid(run) + " skipped"
                );
            }
        }
    }
    if not (comment or moved_to or close or merge) {
        end_post(holder, run, t, said, now);
        return DONE;
    }
    tries = p.tries + 1 if retry else p.tries;
    if retry {
        gap = float(POST_WAITS[min(tries, len(POST_WAITS)) - 1]);
    }
    run.post = post_with(
        p,
        {
            "comment": comment,
            "moved_from": moved_from,
            "moved_to": moved_to,
            "close": close,
            "merge": merge,
            "checks_since": checks_since,
            "tries": tries,
            "said": said,
        },
    );
    return gap;
}

impl tend_posts(holder: Root, runs: list[AgentRun], now: str) -> dict[str, any] {
    kept: dict[str, float] = {};
    sent: dict[str, any] = {"wrote": False, "asks": {}, "kept": kept, "forget": []};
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
        with POSTS as book {
            news = dict(book.news.get(name, {}));
        }
        state = str(news.get("state") or "");
        p: RunPost = run.post;
        if state == "asked" or (state == "kept" and not post_due(news)) {
            continue;
        }
        sent["wrote"] = True;
        if state == "sent" {
            gap = keep_post(holder, run, t, news, now);
            if gap < 0.0 {
                sent["forget"].append(name);
            } else {
                kept[name] = gap;
            }
            continue;
        }
        ask = post_ask(holder, run, t);
        said: list[str] = list(p.said);
        if ask["merge_off"] {
            said.append("not merged: " + str(ask["merge_off"]));
        }
        if not ask["installation"] {
            end_post(
                holder, run, t, said + ["not written: GitHub is not connected"], now
            );
            sent["forget"].append(name);
        } elif not (ask["body"] or ask["labels"] or ask["close"] or ask["merge"]) {
            end_post(holder, run, t, said, now);
            sent["forget"].append(name);
        } else {
            run.post = post_with(
                p,
                {
                    "comment": bool(ask["body"]),
                    "moved_to": p.moved_to if ask["labels"] else "",
                    "close": bool(ask["close"]),
                    "merge": bool(ask["merge"]),
                    "said": said,
                },
            );
            sent["asks"][name] = ask;
        }
    }
    return sent;
}

impl start_posts(sent: dict[str, any]) {
    asks: dict[str, dict[str, any]] = sent["asks"];
    kept: dict[str, float] = sent["kept"];
    with POSTS as book {
        for name in sent["forget"] {
            book.news.pop(name, None);
        }
        for name in kept {
            book.news[name] = {
                "state": "kept",
                "at": time.monotonic(),
                "gap": kept[name],
            };
        }
        for name in asks {
            book.news[name] = {"state": "asked"};
        }
    }
    for name in asks {
        threading.Thread(
            target=send_post,
            args=(str(name), json.dumps(asks[name])),
            name="github-post",
            daemon=True,
        ).start();
    }
}

impl send_post(name: str, ask_text: str) {
    ask: dict[str, any] = json.loads(ask_text);
    got: dict[str, any] = {"state": "sent", "ask": ask, "labels": []};
    try {
        token = installation_token(int(ask["installation"]));
        repo = str(ask["repo"]);
        if not token {
            nothing = {"ok": False, "status": 0, "error": "no_token", "updated_at": ""};
            got["comment"] = nothing;
            got["close"] = nothing;
            got["labels"] = [[w[0], w[1], w[2], nothing] for w in ask["labels"]];
            got["merge"] = {"state": "again", "why": failed_words(nothing)};
        } else {
            if ask["body"] and ask["review"] {
                got["comment"] = brief(
                    post_review(
                        token,
                        repo,
                        int(ask["number"]),
                        str(ask["body"]),
                        str(ask["head"]),
                    ),
                );
            } elif ask["body"] {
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
                shut = close_issue(token, repo, int(ask["close"]));
                got["close"] = {**brief(shut), "already": bool(shut.get("already"))};
            }
            posted: dict[str, any] = got.get("comment") or {};
            if ask["merge"] and (not ask["body"] or posted.get("ok")) {
                got["merge"] = merge_step(
                    token, repo, int(ask["merge"]), str(ask["head"])
                );
            }
        }
    } except Exception as e {
        log().warning("GitHub writes of run " + name + " raised " + type(e).__name__);
    }
    with POSTS as book {
        if name in book.news {
            book.news[name] = got;
        }
    }
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.agents");
}
