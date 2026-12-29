impl runName(key: str) -> str {
    return RUN_NAMES[key] if key in RUN_NAMES else key;
}

impl AgentRuns(
    taskId: str, refreshKey: str = "", onSettled: Callable[[], any] = None
) -> JsxElement {
    has runs: list[AgentRunView] = [],
        tick: int = 0,
        why: str = "",
        missedAt: float = 0.0,
        busy: bool = False,
        seen: Ref[str] = Ref(""),
        showAll: bool = False;

    async can with (taskId, refreshKey, tick) entry {
        got: list[AgentRunView] = [];
        try {
            result = await (root spawn ListRuns(task_id=taskId));
            got = result.reports[0] if result.reports else [];
        } except Exception as e {
            why = failureOf(e);
            missedAt = Date.now();
            return;
        }
        why = "";
        runs = got;
        states = ",".join([r.id + ":" + r.status for r in got]);
        moved = states != seen.current if seen.current else not anyOpen(got);
        if moved and len(got) > 0 and onSettled {
            launch(onSettled());
        }
        seen.current = states;
    }

    useEffect(
        lambda -> any {
            timer: any = 0;
            if why != "refused" and (why or anyOpen(runs)) {
                timer = window.setTimeout(lambda { tick = tick + 1; }, POLL_RUNS_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [runs, missedAt],
    );

    async def act(runId: str, retry: bool) {
        busy = True;
        await actOn(runId, retry);
        busy = False;
        tick = tick + 1;
    }

    shown = runs if showAll else runs[:1];
    return <section
        className="grid grid-cols-1 gap-2"
        hidden={len(runs) == 0}
        aria-label="AI runs"
    >
        {
            if why {
                <StaleDataStrip
                    key="why"
                    kind={why}
                    onRetry={lambda { tick = tick + 1; }}
                />
            }
        }
        <ul className="grid grid-cols-1 gap-2">
            {
                for run in shown {
                    <AgentRunRow
                        key={run.id}
                        run={run}
                        name={runName(run.key)}
                        busy={busy}
                        onRetry={lambda (id: str) { act(id, True) }}
                        onCancel={lambda (id: str) { act(id, False) }}
                        onAnswered={lambda { tick = tick + 1; }}
                    />
                }
            }
        </ul>
        {
            if len(runs) > 1 {
                <button
                    key="more"
                    type="button"
                    className="justify-self-start text-meta text-text-secondary underline underline-offset-2 hover:text-text-primary"
                    onClick={lambda { showAll = not showAll; }}
                >
                    {"Show only the latest"
                        if showAll
                        else "Show " + str(len(runs) - 1) + " earlier"}
                </button>
            }
        }
    </section>;
}
