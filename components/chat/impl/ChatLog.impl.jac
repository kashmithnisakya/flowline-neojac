impl ChatLog(
    turns: list[ChatTurn],
    state: str,
    project: str,
    repo: str,
    roomy: bool,
    onStop: Callable[[], any],
) -> JsxElement {
    waiting = state == "starting" or state == "answering";
    start = "Starts from " + project + "." if project else "Starts from this workspace.";
    reads = "It reads " + repo + " too." if repo else "";
    return <div className="grid gap-4">
        <p data-chat-start="true" className="text-meta text-muted-foreground">
            {start
                + " It reads the workspace through Flowline's tools and changes nothing. "
                + reads}
        </p>
        <ol className="grid grid-cols-1 gap-6" hidden={len(turns) == 0}>
            {
                for t in turns {
                    <ChatTurnView key={str(t.ask.n)} turn={t} live={not t.over} />
                }
            }
        </ol>
        {
            if waiting {
                <Waiting
                    key={state}
                    label={"Starting the agent" if state == "starting" else "Answering"}
                    onStop={onStop}
                    roomy={roomy}
                />
            }
        }
    </div>;
}
