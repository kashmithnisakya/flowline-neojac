impl plural(n: int, word: str) -> str {
    return str(n) + " " + word + ("" if n == 1 else "s");
}

impl runStatus(run: AgentRunView) -> str {
    if run.kind {
        return codingStatus(run);
    }
    if run.status == "queued" {
        return "Retrying" if run.attempts > 0 else "Queued";
    }
    if run.status == "running" {
        return "Reviewing";
    }
    if run.status == "done" {
        return "Changes requested" if run.verdict == "request_changes" else "Commented";
    }
    return run.status[:1].upper() + run.status[1:];
}

impl runLine(run: AgentRunView) -> str {
    if run.kind {
        return codingLine(run);
    }
    if run.status == "done" {
        found = plural(run.comments, "comment");
        return found
            + (", " + str(run.blocking) + " blocking" if run.blocking > 0 else "");
    }
    if run.status == "queued" and run.attempts > 0 {
        return "Attempt "
            + str(run.attempts + 1)
            + " of "
            + str(AGENT_LIMITS["max_attempts"])
            + ". "
            + (run.error or "The last try failed.");
    }
    if run.status == "queued" {
        return "PR #" + str(run.pr_number) + " is next in line.";
    }
    if run.status == "running" {
        return "Reading PR #" + str(run.pr_number) + ".";
    }
    return run.error;
}

impl AgentRunRow(
    run: AgentRunView,
    name: str,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
    onAnswered: Callable[[], any] = None,
) -> JsxElement {
    if run.kind {
        return <CodingRun
            run={run}
            name={name}
            busy={busy}
            onRetry={onRetry}
            onCancel={onCancel}
            onAnswered={onAnswered}
        />;
    }
    live = run.status == "queued" or run.status == "running";
    return <li
        data-run={run.status}
        className={"ai-card text-ui" if live else "flex flex-col gap-2 rounded-xl border bg-card p-3 text-ui"}
    >
        <div className="flex min-w-0 items-center gap-2 font-semibold">
            <AiMark running={run.status == "running"} />
            {name}
            <span
                className={"ml-auto text-meta font-normal " + ("text-danger" if run.status == "failed" else "text-text-secondary")}
            >{runStatus(run)}</span>
        </div>
        <p className={"font-medium" if run.status == "done" else "text-text-secondary"}>
            {runLine(run)}
        </p>
        {
            if run.status == "done" and run.summary {
                <p key="sum" className="break-words text-text-secondary">
                    {run.summary}
                </p>
            }
        }
        <RunActions run={run} busy={busy} onRetry={onRetry} onCancel={onCancel} />
    </li>;
}
