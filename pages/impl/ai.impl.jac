impl tabFromAddress -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    wanted = str(params.get("tab") or "");
    if wanted == "runs" {
        wanted = "activity";
    }
    for t in AI_TABS {
        if t[0] == wanted {
            return wanted;
        }
    }
    return "agents";
}

impl keptShape -> dict[str, any] {
    shape: dict[str, any] = {"state": "", "quiet": True};
    try {
        kept = (localStorage.getItem(AI_SHAPE_KEY) or "").split(":");
        if kept[0] in KEPT_STATES {
            shape["state"] = kept[0];
            shape["quiet"] = len(kept) > 1 and kept[1] == "quiet";
        }
    } except Exception as e {
        return shape;
    }
    return shape;
}

impl keepShape(state: str, quiet: bool) {
    word = "on" if state in ["runs", "tokens"] else state;
    try {
        localStorage.setItem(AI_SHAPE_KEY, word + (":quiet" if quiet else ""));
    } except Exception as e {
        return;
    }
}

impl anyLive(rows: list[AgentRunLine]) -> bool {
    for r in rows {
        if r.status == "queued" or r.status == "running" {
            return True;
        }
    }
    return False;
}

impl page -> JsxPage {
    has started: bool = False,
        cameOn: list[str] = [],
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
        tick: int = 0;

    async can with entry {
        await loadAll();
    }
    useEffect(
        lambda -> any {
            w: any = window;
            params: any = new(w.URLSearchParams, str(w.location.search));
            asked = str(params.get("tab") or "");
            if asked == "key" or asked == "models" {
                blank: dict[str, any] = {};
                w.history.replaceState(blank, "", "/ai?tab=agents");
                openSettings("ai", "");
            }
            onChanged = lambda (e: any) { launch(loadAi()); };
            w.addEventListener(AI_CHANGED, onChanged);
            return lambda { w.removeEventListener(AI_CHANGED, onChanged); };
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
                    agentsState(started, keys, runsToday, dailyLimit), not started and not hasRuns
                );
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [ready, failed, started, hasRuns, keys, runsToday, dailyLimit],
    );

    async def loadAll {
        loading = True;
        failed = False;
        await together([loadSettings(), loadKeys(), fetchRuns(attention, 1)]);
        loading = False;
        ready = True;
    }
    async def loadAi {
        await together([loadSettings(), loadKeys()]);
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
                cameOn = settings.came_on;
            }
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
        }
    }
    async def start(key: str) {
        if starting {
            return;
        }
        starting = True;
        refusal = "";
        try {
            result = await (root spawn StartAgents(provider=AI_PROVIDERS[0]["key"], api_key=key));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                forgetWorkspace();
                await loadAi();
                toast.success("Your agents have started");
                launch(checkKey());
            } else {
                refusal = answer["message"] if answer else "Could not start the agents";
            }
        } except Exception as e {
            refusal = "Could not start the agents. Try again.";
        }
        starting = False;
    }
    async def checkKey {
        try {
            result = await (root spawn TestProvider(provider=AI_PROVIDERS[0]["key"]));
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
        state = agentsState(started, keys, runsToday, dailyLimit) if keys is not None else "";
    }
    quiet = (not started and not hasRuns) if ready else shape["quiet"];
    maker = AI_PROVIDERS[0]["name"];
    words = agentsWords(state, maker, dailyLimit, keys.daily_tokens if keys is not None else 0);
    keyLast = keys.providers[0].key_last if keys is not None else "";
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
        frame = frame + " lg:@min-[44rem]:h-[calc(100dvh-4rem)] lg:@min-[44rem]:min-h-[34rem]";
    }
    return <div className="@container">
        <div className={frame}>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
                <h1 className="page-title">Agents</h1>
                <AiTabs tab={tab} onTab={pickTab} />
                {
                    if dailyLimit > 0 {
                        <span key="used" className="num text-meta text-text-tertiary">
                            {str(runsToday) + " of " + str(dailyLimit) + " runs used today"}
                        </span>
                    }
                }
                <ChatButton className="ml-auto" />
            </div>
            {
                if state == "no-key" or state == "ready" {
                    <StartCard
                        key="start"
                        words={words}
                        provider={AI_PROVIDERS[0]["key"]}
                        maker={maker}
                        keyLast={keyLast if state == "ready" else ""}
                        busy={starting}
                        refused={refusal}
                        onStart={start}
                        onKey={lambda { openSettings("ai", ""); }}
                    />
                } else {
                    <AiState
                        key="state"
                        state={state}
                        words={words}
                        maker={maker}
                        keyLast={keyLast}
                        loading={not ready}
                        onKey={lambda { openSettings("ai", ""); }}
                    />
                }
            }
            {
                if started and len(cameOn) > 0 {
                    <CameOnNote key="news" names={cameOn} onSeen={lambda { launch(seenNote()); }} />
                }
            }
            {
                if visited {
                    <div
                        key="agents"
                        hidden={tab != "agents"}
                        className={"min-h-0 flex-1 flex-col" + (" flex" if tab == "agents" else "")}
                    ><AgentsPanel caption={words.caption if state else ""} /></div>
                }
            }
            {
                if tab != "agents" {
                    <div key="activity" data-ai-layout={"quiet" if quiet else "busy"}>{runs}</div>
                }
            }
        </div>
    </div>;
}
