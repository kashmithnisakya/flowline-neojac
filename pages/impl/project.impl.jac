impl idFromAddress -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    return str(params.get("id") or "");
}

impl page -> JsxPage {
    has view: any = cachedView(),
        keys: AiKeys | None = None,
        runner: str = "",
        fProject: str = idFromAddress() or currentProject(),
        asks: int = 0;

    async can with entry {
        if idFromAddress() {
            pickProject(idFromAddress());
            blank: dict[str, any] = {};
            window.history.replaceState(blank, "", "/project");
        }
        await together([loadView(), loadKeys(), loadRunner()]);
    }
    useEffect(
        lambda -> any {
            onProject = lambda (e: any) { fProject = str(e.detail or ""); };
            onView = lambda (e: any) { view = cachedView() or view; };
            window.addEventListener("flowline:project", onProject);
            window.addEventListener("flowline:workspace", onView);
            return lambda {
                window.removeEventListener("flowline:project", onProject);
                window.removeEventListener("flowline:workspace", onView);
            };
        },
        [],
    );

    async def loadView {
        view = await loadWorkspace();
    }
    async def loadKeys {
        try {
            result = await (root spawn ListAiKeys());
            keys = result.reports[0] if result.reports else None;
        } except Exception as e {
            keys = None;
        }
    }
    async def loadRunner {
        try {
            result = await (root spawn GetAiSettings());
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            runner = settings.runner if settings else "";
        } except Exception as e {
            runner = "";
        }
    }
    async def changed {
        forgetWorkspace();
        await loadView();
    }
    def act(key: str) {
        if key == "repo" {
            asks = asks + 1;
        } else {
            openReady(key, view, runner or ACP_AGENTS[0]["key"]);
        }
    }

    ok = bool(view) and bool(view["ok"]);
    if view and not ok {
        return <LoadFailed
            title="Could not load this project's settings"
            kind={str(view["why"] or "server")}
            onRetry={loadView}
        />;
    }
    active = [p for p in view["projects"] if p.active] if ok else [];
    ids = [jid(p) for p in active];
    pid = fProject if fProject in ids else defaultProject(active);
    picked = [p for p in active if jid(p) == pid];
    repos = [r for r in view["repos"] if r.project_id == pid] if ok else [];
    return <div className="flex min-w-0 flex-col gap-6">
        <ProjectHead projects={active} project={pid} view="settings" />
        {
            if len(picked) > 0 {
                <ProjectSettings
                    key={pid}
                    project={picked[0]}
                    repos={repos}
                    connected={bool(view["github_connected"])}
                    items={readyItems(view, keys, runner or ACP_AGENTS[0]["key"], pid)}
                    asks={asks}
                    onChanged={changed}
                    onAct={act}
                />
            } elif ok {
                <p
                    key="none"
                    className="meta"
                >No project yet. Add one with New project.</p>
            }
        }
    </div>;
}
