impl page -> JsxPage {
    has agent: AgentView | None = None,
        draft: dict[str, any] = {},
        base: dict[str, any] = {},
        nodes: list[dict[str, any]] = [],
        steps: list[StepView] = [],
        roles: list[RoleView] = [],
        repos: list[RepoView] = [],
        models: list[list[str]] = [],
        sandbox: bool = False,
        sel: str = "",
        moved: bool = False,
        edited: bool = False,
        saving: bool = False,
        loading: bool = True,
        missing: bool = False,
        failed: bool = False,
        failKind: str = "server";

    async can with entry {
        await load();
    }

    async def load {
        w: any = window;
        params: any = new(w.URLSearchParams, w.location.search);
        wanted = str(params.get("id") or "");
        loading = True;
        failed = False;
        try {
            shared = await loadWorkspace();
            read = await (root spawn ListAgents());
            keyed = await (root spawn ListAiKeys());
            found: AgentView | None = None;
            for a in (read.reports[0] if read.reports else []) {
                if a.id == wanted {
                    found = a;
                }
            }
            roles = shared["roles"];
            steps = shared["steps"];
            repos = shared["repos"];
            keys: any = keyed.reports[0] if keyed.reports else None;
            models = keys.models if keys else [];
            sandbox = keys.sandbox_ready if keys else False;
            if found is None {
                missing = True;
            } else {
                adopt(found);
            }
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
        }
        loading = False;
    }
    def adopt(a: AgentView) {
        agent = a;
        loaded = draftOf(a);
        base = loaded;
        draft = loaded;
        nodes = layoutOf(a.canvas);
        moved = False;
        edited = False;
    }
    async def save {
        if agent is None or saving {
            return;
        }
        saving = True;
        keep: AgentView = agent;
        try {
            if edited {
                answer = await saveAgentEdits(keep.id, base, draft);
                made: AgentView | None = answer["agent"];
                if not answer["ok"] or made is None {
                    toast.error(answer["message"]);
                    saving = False;
                    return;
                }
                keep = made;
                forgetWorkspace();
            }
            if moved {
                result = await (
                    root spawn SaveAgentCanvas(agent_id=keep.id, canvas=positionsOf(nodes))
                );
                said: any = result.reports[0] if result.reports else None;
                if said and said["ok"] {
                    keep = decode[AgentView](said["agent"]);
                } else {
                    toast.error(said["message"] if said else "Could not save where the nodes sit");
                }
            }
            adopt(keep);
            toast.success("Saved the " + keep.name + " agent");
        } except Exception as e {
            toast.error("Could not save that agent");
        }
        saving = False;
    }
    def moveNode(id: str, x: float, y: float) {
        shifted: list[dict[str, any]] = [];
        for n in nodes {
            if n["id"] == id {
                shifted.append({**n, "x": x, "y": y});
            } else {
                shifted.append(n);
            }
        }
        nodes = shifted;
    }
    def setField(key: str, value: any) {
        updated = {**draft};
        updated[key] = value;
        draft = updated;
        edited = True;
    }
    def resetLayout {
        nodes = layoutOf(Canvas(nodes=[], edges=[]));
        moved = True;
    }
    def discard {
        if agent is not None {
            adopt(agent);
        }
    }

    if missing {
        return <LoadFailed
            title="That agent is gone"
            detail="It was deleted, or this link is wrong. Your other agents are on the Agents page."
            outHref="/ai"
            outLabel="See all agents"
        />;
    }
    if failed and agent is None {
        return <LoadFailed
            title="Could not load that agent"
            kind={failKind}
            onRetry={load}
            retrying={loading}
            outHref="/ai"
            outLabel="See all agents"
        />;
    }
    if agent is None or loading {
        return <Skeleton className="h-[520px] w-full" />;
    }
    status = statusOf(agent, models, sandbox);
    dirty = moved or edited;
    return <div
        data-agent-page=""
        className="flex min-w-0 flex-col gap-3 lg:h-[calc(100dvh-4rem)] lg:min-h-[560px]"
    >
        <div className="flex shrink-0 flex-wrap items-center gap-2">
            <Link
                to="/ai?tab=agents"
                className="inline-flex h-7 items-center rounded-sm px-2 text-ui text-muted-foreground hover:bg-accent"
            >
                    Back to agents
                </Link>
            <AiMark />
            <h1 className="page-title">{agent.name}</h1>
            <span className="chip text-meta text-muted-foreground">
                {roleName(roles, agent.role_id)}
            </span>
            <span
                className={"ai-chip ai-chip-settled" + (" border-warning/60! text-text-primary!" if status[1] == "warn" else "")}
            >{status[0]}</span>
            {
                if dirty {
                    <span key="dirty" className="text-meta text-muted-foreground">
                        Unsaved changes
                    </span>
                }
            }
            <div className="ml-auto flex gap-2">
                <Button variant="outline" onClick={lambda { resetLayout(); }}>
                        Reset layout
                    </Button>
                {
                    if dirty {
                        <Button
                            key="discard"
                            variant="outline"
                            disabled={saving}
                            onClick={lambda { discard(); }}
                        >Discard</Button>
                    }
                }
                {
                    if dirty or saving {
                        <Button
                            key="save"
                            aria-disabled={saving}
                            onClick={lambda {
                                if not saving {
                                    launch(save());
                                }
                            }}
                        >{"Saving…" if saving else "Save"}</Button>
                    }
                }
                <ChatButton />
            </div>
        </div>
        <div className="grid min-h-0 flex-1 gap-3 lg:grid-cols-[minmax(0,1fr)_290px]">
            <AgentCanvas
                agent={agent}
                draft={draft}
                nodes={nodes}
                steps={steps}
                repos={repos}
                sel={sel}
                onSelect={lambda (id: str) { sel = id; }}
                onMove={moveNode}
                onDropped={lambda { moved = True; }}
            />
            <aside className="surface min-h-0 overflow-y-auto p-3" aria-label="Selected node">
                <NodeInspector
                    agent={agent}
                    draft={draft}
                    item={findNode(nodes, sel)}
                    steps={steps}
                    roles={roles}
                    repos={repos}
                    onField={setField}
                />
            </aside>
        </div>
    </div>;
}
