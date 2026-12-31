impl tabFromAddress -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    wanted = str(params.get("tab") or "");
    if wanted == "runs" {
        wanted = "activity";
    }
    if wanted in ["key", "models"] {
        wanted = "settings";
    }
    for t in AI_TABS {
        if t[0] == wanted {
            return wanted;
        }
    }
    return "agents";
}

impl keyFromAddress -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    return str(params.get("key") or "");
}

impl keptShape -> dict[str, any] {
    shape: dict[str, any] = {
        "state": "",
        "quiet": True,
        "runner": ACP_AGENTS[0]["key"],
    };
    try {
        kept = (localStorage.getItem(AI_SHAPE_KEY) or "").split(":");
        if kept[0] in KEPT_STATES {
            shape["state"] = kept[0];
            shape["quiet"] = len(kept) > 1 and kept[1] == "quiet";
            if len(kept) > 2 and kept[2] {
                shape["runner"] = kept[2];
            }
        }
    } except Exception as e {
        return shape;
    }
    return shape;
}

impl keepShape(state: str, quiet: bool, runner: str) {
    word = "on" if state in ["runs", "tokens"] else state;
    try {
        localStorage.setItem(
            AI_SHAPE_KEY, word + (":quiet:" if quiet else "::") + runner
        );
    } except Exception as e {
        return;
    }
}

impl anyLive(rows: list[AgentRunLine]) -> bool {
    for r in rows {
        if r.status in ["queued", "running", "waiting"] {
            return True;
        }
    }
    return False;
}

impl page -> JsxPage {
    has started: bool = False,
        cameOn: list[str] = [],
        runner: str = str(keptShape()["runner"]),
        agents: list[AgentView] = [],
        agentsIn: bool = False,
        agentsFail: str = "",
        keys: AiKeys | None = None,
        rows: list[AgentRunLine] = [],
        hasMore: bool = False,
        hasRuns: bool = False,
        page: int = 1,
        attention: bool = False,
        runsToday: int = 0,
        dailyLimit: int = 0,
        loading: bool = True,
        ready: bool = False,
        shape: dict[str, any] = keptShape(),
        failed: bool = False,
        failKind: str = "server",
        acting: bool = False,
        tab: str = tabFromAddress(),
        visited: bool = tabFromAddress() == "agents",
        starting: bool = False,
        refusal: str = "",
        choosing: bool = False,
        opens: int = 0,
        chooseFor: str = "",
        moving: bool = False,
        moveRefusal: str = "",
        tick: int = 0,
        paused: bool = False,
        pausing: bool = False,
        openKey: str = keyFromAddress(),
        keyAsks: int = 0,
        panelNonce: int = 0,
        wsView: any = cachedView();

    async can with entry {
        await loadAll();
    }
    useEffect(
        lambda -> any {
            w: any = window;
            onAsk = lambda (e: any) {
                detail: dict[str, any] = e.detail;
                openHere(str(detail.get("provider", "")));
            };
            w.addEventListener(AGENT_KEY_EVENT, onAsk);
            return lambda { w.removeEventListener(AGENT_KEY_EVENT, onAsk); };
        },
        [],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if anyLive(rows) {
                timer = window.setTimeout(lambda { refreshRuns() }, POLL_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [rows, tick],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if ready and not failed and keys is not None {
                keepShape(
                    agentsState(started, runner, keys, runsToday, dailyLimit),
                    not started and not hasRuns,
                    runner,
                );
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [ready, failed, started, hasRuns, runner, keys, runsToday, dailyLimit],
    );

    async def loadAll {
        loading = True;
        failed = False;
        await together([
            loadSettings(),
            loadKeys(),
            fetchRuns(attention, 1),
            loadAgents(),
            loadView(),
        ]);
        loading = False;
        ready = True;
    }
    async def loadView {
        wsView = await loadWorkspace();
    }
    async def changed {
        forgetWorkspace();
        await together([loadAi(), loadAgents(), loadView()]);
    }
    async def loadAi {
        await together([loadSettings(), loadKeys()]);
    }
    async def loadAgents {
        try {
            read = await (root spawn ListAgents(today=todayIso()));
            agents = read.reports[0] if read.reports else [];
            agentsFail = "";
        } except Exception as e {
            if len(agents) == 0 {
                agentsFail = failureOf(e);
            } else {
                toast.error("Could not load the agents");
            }
        }
        agentsIn = True;
    }
    async def loadKeys {
        try {
            result = await (root spawn ListAiKeys());
            keys = result.reports[0] if result.reports else None;
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
        }
    }
    async def refreshRuns {
        await together([fetchRuns(attention, page), loadKeys()]);
        tick = tick + 1;
    }
    async def showMore {
        await fetchRuns(attention, page + 1);
    }
    async def fetchRuns(wanted: bool, upTo: int) {
        try {
            result = await (
                root spawn ListAgentRuns(attention=wanted, page=1, page_size=30 * upTo)
            );
            answer: AgentRunPage | None = result.reports[0] if result.reports else None;
            if answer and wanted == attention {
                rows = answer.rows;
                hasMore = answer.has_more;
                if not wanted {
                    hasRuns = len(answer.rows) > 0;
                }
                runsToday = answer.runs_today;
                dailyLimit = answer.daily_limit;
                page = upTo;
            }
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
        }
    }
    async def act(runId: str, retry: bool) {
        acting = True;
        try {
            result = (await (root spawn RetryRun(run_id=runId)))
                if retry
                else (await (root spawn CancelRun(run_id=runId)));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] {
                toast.error(answer["message"]);
            }
            forgetWorkspace();
            await fetchRuns(attention, page);
        } except Exception as e {
            toast.error("Could not change that run");
        }
        acting = False;
    }
    async def pickFilter(wanted: bool) {
        if wanted == attention {
            return;
        }
        attention = wanted;
        rows = [];
        loading = True;
        await fetchRuns(wanted, 1);
        loading = False;
    }
    async def loadSettings {
        try {
            result = await (root spawn GetAiSettings());
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            if settings {
                started = settings.enabled;
                paused = settings.paused;
                cameOn = settings.came_on;
                runner = settings.runner or runner;
            }
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
        }
    }
    async def start(wanted: str, key: str) {
        if starting {
            return;
        }
        starting = True;
        refusal = "";
        try {
            result = await (root spawn StartAgents(runner=wanted, api_key=key));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                forgetWorkspace();
                await together([loadAi(), loadAgents(), loadWorkspace()]);
                toast.success("Your agents have started");
                launch(checkKey(wanted));
            } else {
                refusal = answer["message"] if answer else "Could not start the agents";
            }
        } except Exception as e {
            refusal = "Could not start the agents. Try again.";
        }
        starting = False;
    }
    def choose(roleId: str) {
        chooseFor = roleId;
        moveRefusal = "";
        opens = opens + 1;
        choosing = True;
    }
    async def moveTo(asks: dict[str, any], role: str) {
        moving = True;
        moveRefusal = "";
        try {
            result = await (
                root spawn UseAgent(
                    runner=asks["runner"],
                    model=asks["model"],
                    api_key=asks["api_key"],
                    agent_id=chooseFor if asks["only"] else "",
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                forgetWorkspace();
                await together([loadAi(), loadAgents(), loadWorkspace()]);
                choosing = False;
                toast.success(
                    ("The " + role + " runs" if asks["only"] else "Your agents run")
                        + " on "
                        + codingAgent(asks["runner"]),
                );
                if asks["api_key"] {
                    launch(checkKey(asks["runner"]));
                }
            } else {
                moveRefusal = answer["message"]
                    if answer
                    else "Could not change the agent";
            }
        } except Exception as e {
            moveRefusal = "Could not change the agent. Try again.";
        }
        moving = False;
    }
    async def checkKey(wanted: str) {
        try {
            result = await (root spawn TestProvider(provider=makerOf(wanted)["key"]));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] and answer["error"] == "refused" {
                await loadKeys();
            }
        } except Exception as e {
            return;
        }
    }
    async def seenNote {
        cameOn = [];
        try {
            await (root spawn SeenAlwaysOn());
        } except Exception as e {
            return;
        }
    }
    def openHere(provider: str) {
        openKey = provider;
        keyAsks = keyAsks + 1;
        pickTab("settings");
    }
    def actOn(key: str) {
        if key == "key" {
            openHere(str(makerOf(runner)["key"]));
        } elif key == "tests" {
            pickTab("agents");
            blank: dict[str, any] = {};
            window.history.replaceState(
                blank, "", "/ai?tab=agents&agent=" + str(wsView["guide"].tests_agent)
            );
            panelNonce = panelNonce + 1;
        } else {
            openReady(key, wsView, runner);
        }
    }
    async def pauseAll(wanted: bool) {
        pausing = True;
        try {
            result = await (root spawn PauseAgents(paused=wanted));
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            if settings {
                paused = settings.paused;
            }
            toast.success(
                "Your agents are paused. Queued runs wait until you resume."
                    if wanted
                    else "Your agents run again",
            );
        } except Exception as e {
            toast.error("Could not change that. Try again.");
        }
        pausing = False;
    }
    def pickTab(wanted: str) {
        tab = wanted;
        visited = visited or wanted == "agents";
        w: any = window;
        blank: dict[str, any] = {};
        w.history.replaceState(blank, "", "/ai?tab=" + wanted);
    }

    if failed and len(rows) == 0 {
        return <LoadFailed
            title="Could not load the agents"
            kind={failKind}
            onRetry={loadAll}
            retrying={loading}
        />;
    }
    state = str(shape["state"]);
    if ready {
        state = agentsState(started, runner, keys, runsToday, dailyLimit)
            if keys is not None
            else "";
        if paused and state in ["on", "runs", "tokens"] {
            state = "paused";
        }
    }
    quiet = (not started and not hasRuns) if ready else shape["quiet"];
    onIt = len([a for a in agents if a.runner == runner]);
    words = agentsWords(
        state,
        runner,
        onIt,
        len(agents),
        dailyLimit,
        keys.daily_tokens if keys is not None else 0,
    );
    held = keyOf(keys, runner);
    asking = [a for a in agents if a.id == chooseFor];
    role = asking[0].name if len(asking) > 0 else "";
    onMain = [a.model for a in agents if a.runner == runner];
    runs = <RunList
        key="activity"
        rows={rows}
        attention={attention}
        hasMore={hasMore}
        loading={loading}
        calm={quiet}
        busy={acting}
        started={started}
        onFilter={pickFilter}
        onMore={showMore}
        onRetry={lambda (id: str) { act(id, True) }}
        onCancel={lambda (id: str) { act(id, False) }}
    />;
    frame = "flex min-w-0 flex-col gap-4";
    if tab == "agents" {
        frame = frame
            + " lg:@min-[44rem]:h-[calc(100dvh-4rem)] lg:@min-[44rem]:min-h-[34rem]";
    }
    return <div className="@container">
        <div className={frame}>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
                <h1 className="page-title">Agents</h1>
                <AiTabs tab={tab} onTab={pickTab} />
                {
                    if dailyLimit > 0 {
                        <span key="used" className="num text-meta text-text-tertiary">
                            {str(runsToday)
                                + " of "
                                + str(dailyLimit)
                                + " runs used today"}
                        </span>
                    }
                }
                <div className="ml-auto flex items-center gap-2">
                    {
                        if started and ready {
                            <Button
                                key="pause"
                                variant="outline"
                                data-pause={"on" if paused else "off"}
                                disabled={pausing}
                                onClick={lambda { launch(pauseAll(not paused)); }}
                            >
                                {"Resume agents" if paused else "Pause all agents"}
                            </Button>
                        }
                    }
                    <ChatButton />
                </div>
            </div>
            {
                if tab == "settings" {
                    <AgentSettings
                        key={"settings-" + str(keyAsks)}
                        keys={keys}
                        runner={runner}
                        agents={agents}
                        started={started}
                        items={readyItems(wsView, keys, runner)}
                        openKey={openKey}
                        onChanged={changed}
                        onChoose={lambda { choose(""); }}
                        onAct={actOn}
                    />
                } elif (state == "no-key" or state == "ready") and keys is not None {
                    <StartCard
                        key={"start-" + runner}
                        runner={runner}
                        keys={keys}
                        busy={starting}
                        refused={refusal}
                        onStart={start}
                        onKey={lambda (r: str) { openHere(str(makerOf(r)["key"])); }}
                    />
                } else {
                    <AiState
                        key="state"
                        state={state}
                        words={words}
                        maker={str(makerOf(runner)["name"])}
                        model={modelOfAll(agents, runner)}
                        keyLast={held.key_last if held is not None else ""}
                        loading={not ready}
                        onAct={lambda {
                            if words.act == "Change agent" {
                                choose("");
                            } elif words.act == "Resume" {
                                launch(pauseAll(False));
                            } elif words.act == "Change limit" {
                                openHere("");
                            } else {
                                openHere(str(makerOf(runner)["key"]));
                            }
                        }}
                    />
                }
            }
            {
                if started and len(cameOn) > 0 and tab != "settings" {
                    <CameOnNote
                        key="news"
                        names={cameOn}
                        onSeen={lambda { launch(seenNote()); }}
                    />
                }
            }
            {
                if visited {
                    <div
                        key="agents"
                        hidden={tab != "agents"}
                        className={"min-h-0 flex-1 flex-col" + (" flex" if tab == "agents" else "")}
                    >
                        <AgentsPanel
                            key={"panel-" + str(panelNonce)}
                            agents={agents}
                            loading={not agentsIn}
                            failKind={agentsFail}
                            caption={words.caption if state else ""}
                            main={runner}
                            keys={keys}
                            onReload={loadAgents}
                            onChoose={choose}
                        />
                    </div>
                }
            }
            {
                if tab == "activity" {
                    <div key="activity" data-ai-layout={"quiet" if quiet else "busy"}>
                        {runs}
                    </div>
                }
            }
        </div>
        <ChooseAgent
            key={"choose-" + str(opens)}
            open={choosing}
            opener={"skill-agent" if chooseFor else "ai-act"}
            onOpenChange={lambda (wanted: bool) { choosing = wanted; }}
        >
            <ChooseForm
                runner={asking[0].runner if role else runner}
                model={asking[0].model if role else (onMain[0] if len(onMain) > 0 else "")}
                role={role}
                total={len(agents)}
                keys={keys}
                busy={moving}
                refused={moveRefusal}
                onUse={lambda (asks: dict[str, any]) { launch(moveTo(asks, role)); }}
                onKey={lambda (r: str) {
                    choosing = False;
                    openHere(str(makerOf(r)["key"]));
                }}
                onCancel={lambda { choosing = False; }}
            />
        </ChooseAgent>
    </div>;
}
