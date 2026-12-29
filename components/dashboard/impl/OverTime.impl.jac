impl total(xs: list[int]) -> int {
    n = 0;
    for x in xs {
        n = n + x;
    }
    return n;
}

impl OverTime(
    history: any,
    filters: any,
    loading: bool,
    failed: bool,
    onRetry: any,
    why: str = "server",
    children: any = None,
) -> JsxElement {
    start = dataFrom(history);
    labels = [
        prettyDay(w)
        for (i, w) in enumerate(history.weeks if history else [])
        if i >= start
    ];
    scope = fromWeek(history.scope if history else [], start);
    done = fromWeek(history.done if history else [], start);
    filled = total(scope) > 0;
    return <section
        className="min-w-0 space-y-3 border-t border-border-subtle pt-6"
        aria-labelledby="over-time"
    >
        <div className="flex flex-wrap items-center gap-2">
            <h2 id="over-time" className="section-title mr-auto">History</h2>
            <Busy active={loading and bool(history)} />
            {filters}
        </div>
        <div className="grid gap-4 @min-[52rem]:grid-cols-2 @min-[52rem]:items-start">
            {
                if failed and not history {
                    <LoadFailed
                        key="fail"
                        title="Could not load the charts"
                        kind={why}
                        onRetry={onRetry}
                        outHref=""
                    />
                } elif not history {
                    <Skeleton key="sk" className="h-72 w-full rounded-xl" />
                } elif not filled {
                    <Panel
                        key="empty"
                        id="over-time-empty"
                        title="No tasks in this range yet"
                    >
                        <p className="text-ui text-text-secondary">
                            The charts fill in as tasks are added and moved to Done.
                        </p>
                    </Panel>
                } elif len(scope) == 1 {
                    <Panel key="first" id="burn-up" title="Burn-up">
                        <p className="text-ui text-text-secondary">
                            {"First week: "
                                + str(scope[0])
                                + (" task" if scope[0] == 1 else " tasks")
                                + " so far, "
                                + str(done[0])
                                + " of them done. The line starts next Monday."}
                        </p>
                    </Panel>
                } else {
                    <div
                        key="burn"
                        className={"grid min-w-0 transition-opacity " + ("opacity-60" if loading else "")}
                        aria-busy={loading}
                    ><BurnUpChart labels={labels} scope={scope} done={done} /></div>
                }
            }
            {children}
        </div>
        {
            if filled {
                <HistoryTable
                    key="table"
                    labels={labels}
                    added={fromWeek(history.added, start)}
                    finished={fromWeek(history.finished, start)}
                    scope={scope}
                    done={done}
                />
            }
        }
    </section>;
}
