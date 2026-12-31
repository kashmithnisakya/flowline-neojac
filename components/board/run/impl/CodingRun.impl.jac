impl CodingRun(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
    onAnswered: Callable[[], any] = None,
) -> JsxElement {
    has open: bool = False,
        headRef: Ref[any] = Ref(),
        askHeld: Ref[bool] = Ref(False);

    live = run.status in ["queued", "running", "waiting"];
    asking = run.status == "waiting" and bool(run.ask.ref) and not run.cancel;
    panelId = "run-" + run.id;
    useEffect(
        lambda -> any {
            lost = not document.activeElement
                or document.activeElement == document.body;
            if not asking and askHeld.current and lost and headRef.current {
                headRef.current.focus();
            }
            askHeld.current = askHeld.current and asking;
            return lambda {};
        },
        [asking],
    );
    return <li
        data-run={run.status}
        data-run-kind={run.kind}
        className={"ai-card text-ui" if live else "flex flex-col gap-2 rounded-xl border bg-card p-3 text-ui"}
    >
        <button
            ref={headRef}
            type="button"
            tabIndex={0}
            aria-expanded={open}
            aria-controls={panelId}
            className="-m-1 flex min-h-11 min-w-0 items-center gap-2 rounded-md p-1 text-left font-semibold lg:min-h-0"
            onClick={lambda { open = not open; }}
        >
            <AiMark running={run.status == "running"} />
            {name}
            <span className="text-text-tertiary">
                <Chevron facing={"down" if open else "right"} />
            </span>
            <span
                className={"ml-auto text-meta font-normal " + ("text-danger" if run.status == "failed" else "text-text-secondary")}
            >{codingStatus(run)}</span>
        </button>
        <p
            className="break-words text-text-secondary"
            title={stampAt(run.ask_until) if asking and not run.ask.answer else None}
        >{codingLine(run)}</p>
        <p className="sr-only" aria-live="polite">
            {"The agent asks: " + run.ask.title
                if asking and not run.ask.answer
                else ""}
        </p>
        {
            if run.status == "done" and run.summary and not open {
                <div key="lead" className="line-clamp-3">
                    <Markdown text={leadOf(run.summary)} />
                </div>
            }
        }
        {
            if run.verdict {
                <RunVerdict key="verdict" run={run} full={open} />
            }
        }
        <div id={panelId} hidden={not open}>
            {
                if open {
                    <RunPanel key="panel" run={run} />
                }
            }
        </div>
        {
            if asking {
                <div key="ask" onFocus={lambda { askHeld.current = True; }}>
                    <AskCard run={run} onAnswered={onAnswered} />
                </div>
            }
        }
        <RunActions run={run} busy={busy} onRetry={onRetry} onCancel={onCancel} />
    </li>;
}
