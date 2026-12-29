impl ChatLog(
    turns: list[ChatTurn],
    state: str,
    project: str,
    repo: str,
    roomy: bool,
    onStop: Callable[[], any],
    onSuggest: Callable[[str], any] = None,
    needsKey: bool = False,
    onKey: Callable[[], any] = None,
) -> JsxElement {
    waiting = state == "starting" or state == "answering";
    fresh = len(turns) == 0 and not waiting;
    start = "Starts from " + project + "."
        if project
        else "Starts from this workspace.";
    reads = "It reads " + repo + " too." if repo else "";
    tools = "Answers from your work, and creates or moves a task when you ask.";
    if fresh {
        return <div
            data-chat-empty="true"
            className="grid min-h-full content-end gap-4"
        >
            <div className="grid gap-1">
                <h3 data-chat-start="true" className="text-page font-semibold">
                    Ask about your work
                </h3>
                <p className="text-ui text-muted-foreground">{tools}</p>
            </div>
            {
                if needsKey {
                    <ChatKeyNote
                        key="key"
                        onKey={lambda {
                            if onKey {
                                onKey();
                            }
                        }}
                    />
                }
            }
            <ul
                className="grid gap-2"
                aria-label="Questions to start with"
                hidden={needsKey}
            >
                {
                    for q in SUGGESTIONS {
                        <li key={q}>
                            <button
                                type="button"
                                data-chat-suggest={q}
                                onClick={lambda {
                                    if onSuggest {
                                        onSuggest(q);
                                    }
                                }}
                                className="flex h-10 w-full items-center rounded-xl border px-3 text-left text-ui hover:bg-bg-hover max-lg:min-h-11"
                            >{q}</button>
                        </li>
                    }
                }
            </ul>
        </div>;
    }
    return <div className="grid gap-4">
        <p data-chat-start="true" className="text-meta text-muted-foreground">
            {start + " " + tools + " " + reads}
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
