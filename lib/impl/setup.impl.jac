impl askedStep -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, str(w.location.search));
    asked = str(params.get("step") or "");
    return asked if asked in SETUP_ORDER else "";
}

impl showStep(step: str) {
    w: any = window;
    blank: dict[str, any] = {};
    w.history.replaceState(blank, "", "/setup?step=" + step);
    w.scrollTo({"top": 0, "left": 0, "behavior": "instant"});
}

impl backToSetup(path: str, search: str) -> bool {
    if path != "/github" or sessionStorage.getItem(INSTALL_BACK) != "setup" {
        return False;
    }
    sessionStorage.removeItem(INSTALL_BACK);
    navigate("/setup?step=github&" + search[1:], {"replace": True});
    return True;
}

impl finishInstall(code: str, installId: int, state: str) {
    try {
        result = await (
            root spawn CompleteGithubInstall(
                code=code, installation_id=installId, state=state
            )
        );
        payload: any = result.reports[0] if result.reports else None;
        forgetWorkspace();
        if payload and payload["ok"] {
            toast.success("GitHub connected");
        } else {
            toast.error(
                payload["message"] if payload else "That install could not be finished."
            );
        }
    } except Exception as e {
        toast.error("Could not finish the GitHub install");
    }
}

impl installFromAddress {
    w: any = window;
    params: any = new(w.URLSearchParams, str(w.location.search));
    installation = str(params.get("installation_id") or "");
    state = str(params.get("state") or "");
    if installation and state and not INSTALL_DONE["pending"] {
        showStep("github");
        installId = 0;
        try {
            installId = int(installation);
        } except Exception as e {
            installId = 0;
        }
        code = str(params.get("code") or "");
        INSTALL_DONE["pending"] = promised(finishInstall(code, installId, state));
    }
    if INSTALL_DONE["pending"] {
        await INSTALL_DONE["pending"];
    }
}

impl pullIssues -> int {
    added = 0;
    rounds = 0;
    more = True;
    while more and rounds < SETUP_ROUNDS {
        rounds = rounds + 1;
        result = await (root spawn SyncGithub());
        payload: any = result.reports[0] if result.reports else None;
        if not payload or not payload["ok"] {
            break;
        }
        added = added + int(payload["auto_added"] or 0);
        more = bool(payload["has_more"]) and not payload["failure"];
    }
    forgetWorkspace();
    return added;
}

impl listRepos -> dict[str, any] {
    got: dict[str, any] = {"rows": [], "problem": ""};
    try {
        result = await (root spawn ListGithubRepos(page=1));
        payload: any = result.reports[0] if result.reports else None;
        if payload and payload["ok"] {
            got["rows"] = payload["rows"];
        } else {
            got["problem"] = payload["message"]
                if payload
                else "GitHub would not list your repositories.";
        }
    } except Exception as e {
        got["problem"] = "Could not reach GitHub.";
    }
    return got;
}

impl linkRepo(full: str, projectId: str, bring: bool) -> str {
    try {
        result = await (root spawn AddRepo(full_name=full, project_id=projectId));
        added: any = result.reports[0] if result.reports else None;
        forgetWorkspace();
        if not added {
            return "Could not link " + full + ". Try again.";
        }
        if not bring {
            await (root spawn SetRepoAutoSync(repo_id=added.id, enabled=False));
            forgetWorkspace();
            return "";
        }
        count = await pullIssues();
        toast.success(
            "Linked "
                + full
                + ": "
                + str(count)
                + (" issue is a task now" if count == 1 else " issues are tasks now"),
        );
    } except Exception as e {
        return "Could not link " + full + ". Try again.";
    }
    return "";
}

impl saveTests(agent: AgentView, text: str, place: str) -> str {
    lines = commandLines(text);
    wrong = commandsProblem(lines);
    if wrong or len(lines) == 0 {
        return wrong;
    }
    answer = await saveAgentEdits(
        agent.id, {"commands": lines + [c for c in agent.commands if c not in lines]}
    );
    if not answer["ok"] {
        return answer["message"];
    }
    forgetWorkspace();
    toast.success(place + " may run " + lines[0]);
    return "";
}
