impl files_changed(n: int) -> str {
    return str(n) + (" file changed" if n == 1 else " files changed");
}

impl pull_news(name: str) -> dict[str, any] {
    news: dict[str, any] = {};
    with PULLS as book {
        news = dict(book.news.get(name, {}));
    }
    return news;
}

impl forget_pull(name: str) {
    with PULLS as book {
        book.news.pop(name, None);
    }
}

impl pull_due(news: dict[str, any]) -> bool {
    tries = int(news.get("tries") or 0);
    gap = PULL_WAITS[min(tries, len(PULL_WAITS)) - 1] if tries else 0;
    return time.monotonic() - float(news.get("at") or 0.0) >= gap;
}

impl pr_arrows(holder: Root, step_id: str) -> list[list[any]] {
    ensure_arrows(holder);
    from_step = resolve(step_id) if step_id else None;
    needing: list[list[any]] = [];
    carrying: list[list[any]] = [];
    if not isinstance(from_step, WorkflowStep) or not owned(holder, from_step) {
        return needing;
    }
    for tr in from_step.transitions {
        onto = resolve(str(tr.get("to") or ""));
        if not isinstance(onto, WorkflowStep) or not owned(holder, onto) {
            continue;
        }
        if onto.needs_pr {
            needing.append([onto, tr]);
        } elif tr.get("carries", "") == "pr" {
            carrying.append([onto, tr]);
        }
    }
    return needing or carrying;
}

impl pull_summary(text: str) -> str {
    kept = [part for part in text.strip().split("\n\n") if "finish_step" not in part];
    return "\n\n".join(kept).strip()[:PULL_SUMMARY];
}

impl pull_ask(holder: Root, run: AgentRun, t: Task) -> dict[str, any] {
    came: RunResult = run.result;
    installation = 0;
    for c in [holder --> [?:GithubConnection]] {
        if c.installation_id > 0 and c.status == "ok" {
            installation = c.installation_id;
        }
    }
    if not installation or not came.branch {
        return {};
    }
    label = "";
    arrows = pr_arrows(holder, run.step_id);
    if t.step_id == run.step_id
        and len(arrows) == 1
        and repo_policy(holder, run.pr_repo, "label_sync")
    {
        label = str(arrows[0][1].get("github_label", "")).strip();
    }
    made = "made this pull request";
    if t.pr_number > 0 and t.pr_state == "merged" and t.gh_repo == run.pr_repo {
        made = "made this cleanup pull request, after #" + str(t.pr_number) + ",";
    }
    lines = ["A Flowline coding agent " + made + " for the task \"" + t.title + "\"."];
    told = pull_summary(came.summary);
    if told {
        lines.append(told);
    }
    if t.gh_issue_number > 0 and t.gh_repo == run.pr_repo {
        lines.append("Closes #" + str(t.gh_issue_number));
    }
    return {
        "installation": installation,
        "repo": run.pr_repo,
        "head": came.branch,
        "base": came.base,
        "title": t.title[:PULL_TITLE],
        "body": "\n\n".join(lines),
        "label": label,
    };
}

impl ask_pull(name: str, ask: dict[str, any]) {
    with PULLS as book {
        held = book.news.get(name, {});
        book.news[name] = {
            "state": "asked",
            "tries": int(held.get("tries") or 0) + 1,
            "at": time.monotonic(),
        };
    }
    threading.Thread(
        target=open_on_thread,
        args=(name, json.dumps(ask)),
        name="pull-request",
        daemon=True,
    ).start();
}

impl open_on_thread(name: str, ask_text: str) {
    ask: dict[str, any] = json.loads(ask_text);
    got: dict[str, any] = {};
    try {
        got = open_pull(
            int(ask["installation"]),
            str(ask["repo"]),
            str(ask["head"]),
            str(ask["base"]),
            str(ask["title"]),
            str(ask["body"]),
            str(ask["label"]),
        );
    } except Exception as e {
        log().warning("pull request " + name + " raised " + type(e).__name__);
        got = {"ok": False, "why": "GitHub did not open the pull request."};
    }
    with PULLS as book {
        held = book.news.get(name);
        if held is not None and got.get("ok") {
            book.news[name] = {**held, **got, "state": "open"};
        } elif held is not None {
            book.news[name] = {
                **held,
                "state": "failed",
                "why": str(got.get("why") or ""),
                "at": time.monotonic(),
            };
        }
    }
}

impl link_pull(
    holder: Root,
    run: AgentRun,
    t: Task,
    news: dict[str, any],
    now: str,
    verb: str = "opened",
) {
    number = int(news["number"]);
    t.pr_link = str(news.get("url") or "");
    t.pr_number = number;
    t.pr_state = "open";
    if not t.gh_repo {
        t.gh_repo = run.pr_repo;
    }
    for name in news.get("labels") or [] {
        t.pr_labels = shift_label(t.pr_labels, str(name), True);
    }
    what = "AI coding run · "
        + files_changed(run.result.files)
        + " · "
        + verb
        + " PR "
        + run.pr_repo
        + " #"
        + str(number);
    if t.step_id != run.step_id {
        t.updated_at = now;
        record_task_event(holder, t, what, now);
        return;
    }
    left = resolve(run.step_id);
    named = left.name if isinstance(left, WorkflowStep) else "its step";
    arrows = pr_arrows(holder, run.step_id);
    stays = "";
    if not arrows {
        stays = "no arrow out of " + named + " takes a pull request";
    } elif len(arrows) > 1 {
        stays = "more than one arrow out of " + named + " takes a pull request";
    } else {
        stays = arrows[0][0].refusal(t.due_date, t.pr_link);
    }
    if stays {
        t.updated_at = now;
        record_task_event(
            holder, t, what + " · Stayed on " + named + " · " + stays, now
        );
        return;
    }
    land_on_step(holder, t, arrows[0][0], what, now, {}, "", True);
    plan_post(
        holder, run, t, RunPost(moved_from=run.step_id, moved_to=jid(arrows[0][0]))
    );
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.agents");
}
