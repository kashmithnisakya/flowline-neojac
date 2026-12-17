impl CodingRun(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement {
    has open: bool = False;

    live = run.status == "queued" or run.status == "running";
    panelId = "run-" + run.id;
    return <li
        data-run={run.status}
        data-run-kind={run.kind}
        className={"ai-card text-[13px]" if live else "flex flex-col gap-2 rounded-xl border bg-card p-3 text-[13px]"}
    >
        <button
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
                className={"ml-auto text-[12.5px] font-normal " + ("text-danger" if run.status == "failed" else "text-text-secondary")}
            >{codingStatus(run)}</span>
        </button>
        <p className="break-words text-text-secondary">{codingLine(run)}</p>
        {
            if run.status == "done" and run.summary and not open {
                <div key="lead" className="line-clamp-3">
                    <Markdown text={leadOf(run.summary)} />
                </div>
            }
        }
        <div id={panelId} hidden={not open}>
            {
                if open {
                    <RunPanel key="panel" run={run} />
                }
            }
        </div>
        <RunActions run={run} busy={busy} onRetry={onRetry} onCancel={onCancel} />
    </li>;
}
