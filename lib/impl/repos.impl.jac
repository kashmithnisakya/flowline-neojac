impl flipRepo(key: str, repoId: str, on: bool) -> bool {
    try {
        result: any = None;
        if key == "auto_sync" {
            result = await (root spawn SetRepoAutoSync(repo_id=repoId, enabled=on));
        } elif key == "auto_done" {
            result = await (root spawn SetRepoAutoDone(repo_id=repoId, enabled=on));
        } elif key == "auto_close" {
            result = await (root spawn SetRepoAutoClose(repo_id=repoId, enabled=on));
        } elif key == "label_sync" {
            result = await (root spawn SetRepoLabelSync(repo_id=repoId, enabled=on));
        } else {
            result = await (root spawn SetRepoAutoIssue(repo_id=repoId, enabled=on));
        }
        payload: any = result.reports[0] if result.reports else None;
        forgetWorkspace();
        if payload and payload["ok"] {
            said = SWITCH_WORDS[key][0 if on else 1];
            if key == "auto_issue" and on and len(payload["turned_off"] or []) > 0 {
                said = said + " · turned off for " + ", ".join(payload["turned_off"]);
            }
            if key == "label_sync" and on and int(payload["labels"] or 0) > 0 {
                said = said + " · created " + str(payload["labels"]) + " labels";
            }
            toast.success(said);
            return True;
        }
    } except Exception as e {
        forgetWorkspace();
    }
    toast.error("Could not update that repository");
    return False;
}

impl makeMainRepo(projectId: str, repoId: str) -> bool {
    try {
        result = await (root spawn SetMainRepo(project_id=projectId, repo_id=repoId));
        answer: any = result.reports[0] if result.reports else None;
        forgetWorkspace();
        if answer and answer["ok"] {
            return True;
        }
    } except Exception as e {
        forgetWorkspace();
    }
    toast.error("Could not make that the main repository");
    return False;
}

impl removeRepo(repoId: str) -> bool {
    try {
        await (root spawn RemoveRepo(repo_id=repoId));
        forgetWorkspace();
        return True;
    } except Exception as e {
        toast.error("Could not remove that repository");
    }
    return False;
}

impl pickableRepos -> list[GhRepoRow] {
    got = await listRepos();
    found: list[GhRepoRow] = [];
    for r in got["rows"] {
        found.append(
            GhRepoRow(
                full_name=str(r["full_name"]),
                private=bool(r["private"]),
                description=str(r["description"] or ""),
                attached=bool(r["attached"]),
            ),
        );
    }
    if got["problem"] {
        toast.error(got["problem"]);
    }
    return found;
}
