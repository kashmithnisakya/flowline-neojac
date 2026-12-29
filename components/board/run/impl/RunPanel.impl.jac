impl RunPanel(run: AgentRunView) -> JsxElement {
    has rows: list[RunEventView] = [],
        loaded: bool = False,
        why: str = "",
        reading: bool = False,
        held: Ref[RunEventPage] = Ref(RunEventPage(rows=[])),
        wanted: Ref[int] = Ref(0),
        going: Ref[bool] = Ref(False);

    async def catchUp {
        if going.current {
            return;
        }
        going.current = True;
        reading = True;
        trouble = "";
        try {
            more = True;
            while more {
                page = await eventsAfter(run.id, held.current.last_seq);
                held.current = RunEventPage(
                    rows=mergeEvents(held.current.rows, page.rows),
                    last_seq=page.last_seq,
                );
                more = len(page.rows) > 0
                    and (page.has_more or page.last_seq < wanted.current);
            }
        } except Exception as e {
            trouble = failureOf(e);
        }
        going.current = False;
        reading = False;
        rows = held.current.rows;
        why = trouble;
        loaded = loaded or not trouble;
    }

    can with (run.seq, run.status) entry {
        wanted.current = run.seq;
        launch(catchUp());
    }

    return <div className="grid grid-cols-1 gap-3 border-t pt-3" aria-busy={reading}>
        <RunFacts run={run} />
        {
            if why {
                <StaleDataStrip
                    key="why"
                    title={("Could not refresh. " if loaded else "Could not load the steps. ") + failureText(why)}
                    kind={why}
                    onRetry={catchUp}
                    retrying={reading}
                />
            }
        }
        {
            if loaded {
                <RunPlan
                    key="plan"
                    entries={planOf(rows, run.attempts)}
                    live={run.status in ["running", "waiting"]}
                />
            }
        }
        {
            if loaded {
                <RunSteps key="steps" run={run} rows={rows} />
            } elif not why {
                <div key="wait" className="grid gap-2">
                    <Skeleton className="h-3.5 w-4/5" />
                    <Skeleton className="h-3.5 w-3/5" />
                </div>
            }
        }
    </div>;
}
