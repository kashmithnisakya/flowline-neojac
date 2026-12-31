impl RunVerdict(run: AgentRunView, full: bool = False) -> JsxElement {
    return <div
        data-run-verdict={run.verdict}
        className="flex flex-col gap-1 border-t pt-2"
    >
        <p className="text-meta text-text-secondary">
            Verdict <span className="font-mono text-text-primary">
                {run.verdict}
            </span></p>
        {
            if run.verdict_note {
                <div
                    key="note"
                    className={"break-words" if full else "line-clamp-3 break-words"}
                ><Markdown text={run.verdict_note} /></div>
            }
        }
    </div>;
}
