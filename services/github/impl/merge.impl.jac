impl post_review(
    token: str, full_name: str, number: int, body: str, sha: str
) -> dict[str, any] {
    payload: dict[str, any] = {"event": "COMMENT", "body": body};
    if sha {
        payload["commit_id"] = sha;
    }
    return gh_request(
        token,
        "POST",
        "/repos/" + full_name + "/pulls/" + str(number) + "/reviews",
        {},
        payload,
    );
}

impl retry_later(got: dict[str, any]) -> bool {
    status = int(got.get("status") or 0);
    return status == 0 or status >= 500 or got.get("error") == "rate_limited";
}

impl github_why(got: dict[str, any]) -> str {
    said = str(got.get("message") or "").strip();
    if said {
        return said[:WHY_MAX];
    }
    return "GitHub answered " + str(int(got.get("status") or 0));
}

impl named(names: list[str], one: str, many: str) -> str {
    return (one if len(names) == 1 else many) + " " + ", ".join(names[:5]);
}

impl pull_checks(token: str, full_name: str, sha: str) -> dict[str, any] {
    base = "/repos/" + full_name + "/commits/" + sha;
    runs = gh_request(token, "GET", base + "/check-runs", {"per_page": 100});
    marks = gh_request(token, "GET", base + "/status", {"per_page": 100});
    waiting: list[str] = [];
    failed: list[str] = [];
    again = False;
    read = True;
    for got in [runs, marks] {
        if not got["ok"] {
            again = again or retry_later(got);
            read = False;
        }
    }
    data: any = runs.get("data");
    found: any = data.get("check_runs")
        if runs["ok"] and isinstance(data, dict)
        else [];
    for c in found if isinstance(found, list) else [] {
        name = str(c.get("name") or "a check");
        if str(c.get("status") or "") != "completed" {
            waiting.append(name);
        } elif str(c.get("conclusion") or "") in FAILED_CHECKS {
            failed.append(name);
        }
    }
    data = marks.get("data");
    found = data.get("statuses") if marks["ok"] and isinstance(data, dict) else [];
    for s in found if isinstance(found, list) else [] {
        name = str(s.get("context") or "a status");
        state = str(s.get("state") or "");
        if state == "pending" {
            waiting.append(name);
        } elif state in ["failure", "error"] {
            failed.append(name);
        }
    }
    return {"again": again, "read": read, "waiting": waiting, "failed": failed};
}

impl merge_methods(token: str, full_name: str) -> list[str] {
    got = gh_request(token, "GET", "/repos/" + full_name);
    data: any = got.get("data");
    if not got["ok"] or not isinstance(data, dict) {
        return list(MERGE_ORDER);
    }
    allowed = [m for m in MERGE_ORDER if data.get(ALLOWED_BY[m]) is not False];
    return allowed or list(MERGE_ORDER);
}

impl merge_pull(token: str, full_name: str, number: int, sha: str) -> dict[str, any] {
    path = "/repos/" + full_name + "/pulls/" + str(number) + "/merge";
    got: dict[str, any] = {"ok": False, "status": 0, "message": ""};
    for method in merge_methods(token, full_name) {
        got = gh_request(token, "PUT", path, {}, {"merge_method": method, "sha": sha});
        got["method"] = method;
        refused = str(got.get("message") or "").lower();
        if got["ok"] or got.get("status") != 405 or "not allowed" not in refused {
            return got;
        }
    }
    return got;
}

impl merge_step(token: str, full_name: str, number: int, sha: str) -> dict[str, any] {
    pull = gh_request(token, "GET", "/repos/" + full_name + "/pulls/" + str(number));
    pr: any = pull.get("data");
    if not pull["ok"] or not isinstance(pr, dict) {
        return {
            "state": "again" if retry_later(pull) else "stop",
            "why": github_why(pull),
        };
    }
    head: any = pr.get("head");
    base: any = pr.get("base");
    at = str(head.get("sha") or "") if isinstance(head, dict) else "";
    onto = str(base.get("ref") or "its base") if isinstance(base, dict) else "its base";
    shape = str(pr.get("mergeable_state") or "unknown");
    if pr.get("merged") {
        return {"state": "gone", "why": "it was merged on GitHub"};
    }
    if str(pr.get("state") or "") != "open" {
        return {"state": "stop", "why": "the pull request was closed"};
    }
    if at != sha {
        return {
            "state": "stop",
            "why": "it has commits Flowline's review did not read",
        };
    }
    if shape == "dirty" {
        return {"state": "stop", "why": "it conflicts with " + onto};
    }
    if shape == "draft" or pr.get("draft") {
        return {"state": "stop", "why": "it is a draft"};
    }
    if shape == "unknown" {
        return {"state": "wait", "why": "GitHub did not say whether it can be merged"};
    }
    checks = pull_checks(token, full_name, sha);
    if checks["failed"] {
        return {
            "state": "stop",
            "why": named(checks["failed"], "the check", "the checks") + " failed",
        };
    }
    if checks["waiting"] {
        return {
            "state": "wait",
            "why": named(checks["waiting"], "the check", "the checks")
                + " did not finish",
        };
    }
    if checks["again"] {
        return {"state": "again", "why": "GitHub could not be reached"};
    }
    if not checks["read"] and shape == "unstable" {
        return {"state": "wait", "why": "a check did not pass", "hint": NO_CHECKS};
    }
    got = merge_pull(token, full_name, number, sha);
    unseen = not checks["read"]
        and "status check" in str(got.get("message") or "").lower();
    if not got["ok"] and unseen {
        return {
            "state": "wait",
            "why": "a required check has not passed",
            "hint": NO_CHECKS,
        };
    }
    if not got["ok"] {
        return {
            "state": "again" if retry_later(got) else "stop",
            "why": github_why(got),
        };
    }
    data: any = got.get("data");
    return {
        "state": "merged",
        "method": str(got.get("method") or "merge"),
        "sha": str(data.get("sha") or "") if isinstance(data, dict) else "",
    };
}
