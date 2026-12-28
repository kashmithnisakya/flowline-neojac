impl CommandsField(
    agent: AgentView,
    text: str,
    count: int,
    problem: str,
    saving: bool,
    onText: Callable[[str], any],
) -> JsxElement {
    return <div className="flex flex-col gap-2">
        {
            if problem {
                <div key="problem" id="commands-problem" role="alert">
                    <ErrorNote message={problem} />
                </div>
            }
        }
        <Textarea
            id="commands-text"
            aria-label={"Allowed commands for " + agent.name}
            aria-invalid={bool(problem)}
            aria-describedby={"commands-help" + (" commands-problem" if problem else "")}
            readOnly={saving}
            spellCheck={False}
            placeholder="python -m pytest"
            className="min-h-24 resize-none font-mono"
            value={text}
            onChange={lambda (e: any) { onText(e.target.value) }}
        />
        <p id="commands-help" className="meta flex flex-wrap justify-between gap-x-4">
            <span>
                One a line. A line allows that command, or it with more words after it.
            </span>
            <span data-commands-count="true" className="num">
                {str(count) + " of " + str(AGENT_SETUP["commands"])}
            </span>
        </p>
    </div>;
}
