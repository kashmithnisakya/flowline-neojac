impl AgentsPanel(onGoKeys: Callable[[], any]) -> JsxElement {
    has agents: list[AgentView] = [],
        steps: list[StepView] = [],
        repos: list[RepoView] = [],
        models: list[list[str]] = [],
        sandbox: bool = False,
        loading: bool = True,
        picked: str = "",
        sheetOpen: bool = False,
        draft: dict[str, any] = BLANK_DRAFT,
        refused: str = "",
        saving: bool = False,
        busyId: str = "",
        needKey: bool = False;

    async can with entry {
        await together([loadShared(), loadAgents(), loadKeys()]);
        loading = False;
    }

    async def loadShared {
        ws = await loadWorkspace();
        steps = ws["steps"];
        repos = ws["repos"];
    }
    async def loadAgents {
        try {
            read = await (root spawn ListAgents(today=todayIso()));
            agents = read.reports[0] if read.reports else [];
        } except Exception as e {
            toast.error("Could not load the agents");
        }
    }
    async def loadKeys {
        try {
            keyed = await (root spawn ListAiKeys());
            keys: any = keyed.reports[0] if keyed.reports else None;
            if keys {
                models = keys.models;
                sandbox = keys.sandbox_ready;
            }
        } except Exception as e {
            toast.error("Could not load the key");
        }
    }
    async def toggle(id: str, wanted: bool) {
        busyId = id;
        needKey = False;
        try {
            result = await (root spawn SetAgentEnabled(agent_id=id, enabled=wanted));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] {
                if answer["error"] == "no_model" and len(models) == 0 {
                    needKey = True;
                } else {
                    toast.error(answer["message"]);
                }
            }
            forgetWorkspace();
            await loadAgents();
        } except Exception as e {
            toast.error("Could not change that agent");
        }
        busyId = "";
    }
    async def save {
        if saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveAgent(
                    agent_id=draft["id"],
                    role_id=draft["role_id"],
                    steps=draft["steps"],
                    duties=draft["duties"],
                    prompt=draft["prompt"],
                    rules=draft["rules"],
                    model=draft["model"],
                    commands=draft["commands"],
                    repo_id=draft["repo_id"],
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                made = decode[AgentView](answer["agent"]);
                sheetOpen = False;
                forgetWorkspace();
                await loadAgents();
                toast.success("Saved the " + made.name + " agent");
            } elif answer {
                refused = answer["message"];
            } else {
                toast.error("Could not save that agent");
            }
        } except Exception as e {
            toast.error("Could not save that agent");
        }
        saving = False;
    }
    def startEdit(a: AgentView) {
        draft = draftOf(a);
        refused = "";
        sheetOpen = True;
    }
    def setField(key: str, value: any) {
        updated = {**draft};
        updated[key] = value;
        draft = updated;
        refused = "";
    }

    mine = [a for a in agents if a.for_role];
    older = [a for a in agents if not a.for_role];
    shown = [a for a in mine if a.id == picked];
    if len(shown) == 0 and len(mine) > 0 {
        shown = [mine[0]];
    }
    return <div className="flex flex-col gap-3">
        <div className="flex flex-col gap-1">
            <p className="text-ui text-muted-foreground">
                    One agent for each role. Each runs through the Agent Client Protocol, in a sandbox, on your Anthropic key.
                </p>
            <p className="meta">
                    For now a run reads the repository and reports what it would change. It changes no file and opens no pull request.
                </p>
        </div>
        {
            if not sandbox and not loading {
                <p key="nohost" className="meta" data-no-host="true">
                        This server is not set up to run agents, so none can be turned on.
                    </p>
            }
        }
        {
            if needKey {
                <KeyNeeded
                    key="key"
                    text="An agent runs on your own Anthropic key, and none is saved yet. Save it under Key, then turn the agent on."
                    onGoKeys={onGoKeys}
                />
            }
        }
        <AgentTable
            agents={mine}
            steps={steps}
            sandbox={sandbox}
            picked={shown[0].id if len(shown) > 0 else ""}
            busyId={busyId}
            loading={loading}
            onPick={lambda (id: str) { picked = id; }}
            onToggle={toggle}
        />
        {
            for a in shown {
                <AgentCard key={a.id} agent={a} repos={repos} onEdit={lambda { startEdit(a); }} />
            }
        }
        {
            if len(older) > 0 {
                <OlderAgents key="older" agents={older} />
            }
        }
        <AgentSheet
            open={sheetOpen}
            draft={draft}
            repos={repos}
            refused={refused}
            saving={saving}
            onField={setField}
            onSave={lambda { launch(save()); }}
            onOpenChange={lambda (o: bool) { sheetOpen = o; }}
        />
    </div>;
}
