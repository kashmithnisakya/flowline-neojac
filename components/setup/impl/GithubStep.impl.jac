impl GithubStep(
    projectId: str,
    projectName: str,
    onNext: Callable[[], any],
    onBack: Callable[[], any],
) -> JsxElement {
    has loading: bool = True,
        connected: bool = False,
        gaps: list[str] = [],
        rows: list[dict[str, any]] = [],
        picked: str = "",
        bring: bool = True,
        linked: str = "",
        landing: str = "the first step",
        busy: bool = False,
        problem: str = "";

    async can with entry {
        await installFromAddress();
        ws = await loadWorkspace();
        view: any = ws["github"];
        connected = bool(view and view.connected);
        gaps = view.missing_config if view else [];
        mine = [r.full_name for r in ws["repos"] if r.project_id == projectId];
        linked = mine[0] if len(mine) > 0 else "";
        starts = [s.name for s in ws["steps"] if s.kind == "start"];
        landing = starts[0] if len(starts) > 0 else landing;
        if connected and not linked {
            listed = await listRepos();
            rows = listed["rows"];
            problem = listed["problem"];
            most = -1;
            for r in rows {
                if not r["attached"] and int(r["open_issues"]) > most {
                    most = int(r["open_issues"]);
                    picked = str(r["full_name"]);
                }
            }
        }
        loading = False;
    }
    async def connect {
        busy = True;
        problem = "";
        try {
            result = await (root spawn StartGithubInstall());
            payload: any = result.reports[0] if result.reports else None;
            if payload and payload["ok"] and payload["url"] {
                sessionStorage.setItem(INSTALL_BACK, "setup");
                window.location.href = payload["url"];
                return;
            }
            problem = payload["message"] if payload else "Could not start the install.";
        } except Exception as e {
            problem = "Could not start the GitHub install.";
        }
        busy = False;
    }
    async def link {
        busy = True;
        problem = await linkRepo(picked, projectId, bring) if picked else "";
        busy = False;
        if not problem {
            launch(onNext());
        }
    }

    return <GithubView
        at={{"loading": loading, "connected": connected, "gaps": gaps, "rows": rows, "picked": picked, "bring": bring, "linked": linked, "landing": landing, "projectName": projectName, "busy": busy, "problem": problem}}
        onPick={lambda (name: str) { picked = name; }}
        onBring={lambda (v: bool) { bring = v; }}
        onConnect={connect}
        onLink={link}
        onNext={onNext}
        onBack={onBack}
    />;
}
