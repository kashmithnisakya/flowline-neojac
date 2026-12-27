impl ensure_verdicts(holder: Root) {
    boxes = [holder --> [?:WorkflowSteps]];
    if not boxes or boxes[0].verdicts_at {
        return;
    }
    ensure_arrows(holder);
    steps = [boxes[0] --> [?:WorkflowStep]];
    wanted = template_verdicts();
    names: dict[str, str] = {jid(s): s.name.strip().lower() for s in steps};
    for s in steps {
        if all(["verdict" in tr for tr in s.transitions]) {
            continue;
        }
        kept: list[dict[str, str]] = [];
        for tr in s.transitions {
            copy = dict(tr);
            if "verdict" not in copy {
                into = names.get(str(tr.get("to", "")), "");
                copy["verdict"] = wanted.get(names[jid(s)] + "|" + into, "");
            }
            kept.append(copy);
        }
        s.transitions = kept;
    }
    boxes[0].verdicts_at = now_iso();
}

impl template_verdicts -> dict[str, str] {
    out: dict[str, str] = {};
    for line in FLOW_LINE_TEMPLATES {
        if line["key"] != SETUP_TEMPLATE or "link_verdicts" not in line {
            continue;
        }
        names = [str(st["name"]).strip().lower() for st in line["steps"]];
        said: list[str] = line["link_verdicts"];
        for (i, pair) in enumerate(line["links"]) {
            if i < len(said) and said[i] {
                out[names[pair[0]] + "|" + names[pair[1]]] = said[i];
            }
        }
    }
    return out;
}

impl step_verdicts(holder: Root, step_id: str) -> list[list[any]] {
    ensure_verdicts(holder);
    from_step = resolve(step_id) if step_id else None;
    found: list[list[any]] = [];
    if not isinstance(from_step, WorkflowStep) or not owned(holder, from_step) {
        return found;
    }
    for tr in from_step.transitions {
        said = str(tr.get("verdict", "")).strip();
        onto = resolve(str(tr.get("to") or ""));
        if said and said != HOLD and isinstance(onto, WorkflowStep) and owned(holder, onto) {
            found.append([said, onto, tr]);
        }
    }
    return found;
}

impl reviews_here(holder: Root, step_id: str) -> bool {
    return any([v[2].get("trigger", "") == "pr_merged" for v in step_verdicts(holder, step_id)]);
}

impl give_verdict(holder: Root, run_id: str, verdict: str, note: str) -> dict[str, any] {
    run = open_run(holder, run_id);
    if run is None or run.status != "running" {
        return {"ok": False, "message": ENDED};
    }
    offered = [v[0] for v in step_verdicts(holder, run.step_id)] + [HOLD];
    said = verdict.strip().lower();
    if said not in offered {
        return {"ok": False, "message": "This step's verdicts are " + ", ".join(offered) + "."};
    }
    kept = note.strip();
    for secret in saved_secrets(holder) {
        kept = kept.replace(secret, HIDDEN);
    }
    run.verdict = said;
    run.verdict_note = kept[:NOTE_MAX];
    t = resolve(run.task_id);
    alone = isinstance(t, Task) and on_its_own(holder, t);
    return {
        "ok": True,
        "verdict": said,
        "offered": offered,
        "moves": alone,
        "note": "" if alone else NOT_ON_ITS_OWN,
    };
}

impl finish_words(holder: Root, run: AgentRun, edit: bool) -> str {
    at = resolve(run.step_id) if run.step_id else None;
    named = at.name if isinstance(at, WorkflowStep) else "this step";
    rows: list[str] = [];
    for v in step_verdicts(holder, run.step_id) {
        label = str(v[2].get("label", "")).strip();
        when = " once its pull request is merged" if v[2].get("trigger", "") == "pr_merged" else "";
        rows.append(
            "- `"
                + v[0]
                + "`: the task moves to "
                + v[1].name
                + when
                + (" (" + label + ")" if label else "")
                + ".",
        );
    }
    rows.append(
        "- `" + HOLD + "`: the task stays on " + named + " for a person. Say what they need to do."
    );
    words = "# How to finish\n\nThis project runs on its own: nobody watches this run, and nobody "
        + "answers its asks. When your work is done, call Flowline's finish_step tool once, with "
        + "this task's id, one verdict and a comment in Markdown for the people who follow the "
        + "task. The verdicts "
        + named
        + " offers:\n\n"
        + "\n".join(rows);
    if edit {
        words = words
            + "\n\nA change you make to the files is pushed and opened as a pull request, which "
            + "moves the task on by itself. Give a verdict only when you make no change.";
    }
    return words;
}

impl before_words(holder: Root, run: AgentRun) -> str {
    for r in runs_of_task(holder, run.task_id) {
        if jid(r) == jid(run) or r.status != "done" {
            continue;
        }
        if r.verdict in ["", HOLD] or r.step_id == run.step_id or not r.verdict_note.strip() {
            return "";
        }
        was = resolve(r.step_id) if r.step_id else None;
        named = was.name if isinstance(was, WorkflowStep) else "the step before";
        return "# What "
            + named
            + " said\n\nIts agent gave the verdict `"
            + r.verdict
            + "`, with this comment:\n\n"
            + r.verdict_note.strip();
    }
    return "";
}

impl follow_verdict(holder: Root, run: AgentRun, t: Task, what: str, now: str) -> bool {
    if not run.verdict {
        return False;
    }
    said = what + " · " + run.verdict;
    if not on_its_own(holder, t) {
        record_task_event(holder, t, said + " · Kept: the project does not run on its own", now);
        return True;
    }
    at = resolve(run.step_id) if run.step_id else None;
    named = at.name if isinstance(at, WorkflowStep) else "its step";
    review = reviews_here(holder, run.step_id);
    pull = open_pull_of(t, t.gh_repo) if review else 0;
    head = pushed_head(holder, t, pull, t.gh_repo) if pull else "";
    stays = "";
    merge_onto = "";
    if t.step_id != run.step_id {
        stays = "Stayed: the task had left " + named;
    } elif run.verdict == HOLD {
        stays = "Held on " + named + " for a person";
    } else {
        stays = "Stayed on " + named + ": no arrow out of it takes that verdict";
        for v in step_verdicts(holder, run.step_id) {
            if v[0] != run.verdict {
                continue;
            }
            onto: WorkflowStep = v[1];
            merged = v[2].get("trigger", "") == "pr_merged";
            refused = onto.refusal(t.due_date, t.pr_link);
            over = "" if merged or refused else rounds_over(holder, t, onto);
            if merged and not head {
                stays = "Moves to " + onto.name + " once the pull request is merged";
            } elif refused or over {
                stays = "Stayed on " + named + " · " + (refused or over);
            } elif merged {
                stays = "Merges PR " + t.gh_repo + " #" + str(pull) + " once its checks pass";
                merge_onto = jid(onto);
            } else {
                left = t.step_id;
                land_on_step(holder, t, onto, said, now, {}, "", True);
                plan_post(
                    holder,
                    run,
                    t,
                    RunPost(
                        comment=True,
                        review=review,
                        head=head,
                        moved_from=left,
                        moved_to=jid(onto),
                        after="Moved to " + onto.name,
                    ),
                );
                return True;
            }
        }
    }
    plan_post(
        holder,
        run,
        t,
        RunPost(
            comment=True,
            review=review,
            head=head,
            merge=bool(merge_onto),
            merge_onto=merge_onto,
            after=stays,
        ),
    );
    record_task_event(holder, t, said + " · " + stays, now);
    return True;
}
