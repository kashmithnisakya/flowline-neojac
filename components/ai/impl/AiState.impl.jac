impl AiState(
    state: str,
    words: AgentsWords,
    maker: str,
    keyLast: str,
    loading: bool,
    onKey: Callable[[], any],
) -> JsxElement {
    stopped = state not in ["", "on"];
    return <section
        className={"surface flex min-h-12 shrink-0 flex-wrap items-center gap-x-6 gap-y-3 px-4 py-3" + (" border-warning/60" if stopped else "")}
        aria-labelledby="ai-state-title"
        data-ai-state={state or "unknown"}
    >
        <div className="min-w-0 flex-1 basis-60" aria-busy={state == ""}>
            {
                if state {
                    <h2 key="title" id="ai-state-title" className="section-title">{words.title}</h2>
                } else {
                    <h2 key="wait" id="ai-state-title" className="flex h-6 items-center">
                        <span className="sr-only">Checking your agents</span>
                        <Skeleton className="h-4 w-48" />
                    </h2>
                }
            }
            {
                if state {
                    <p key="note" className="text-meta text-pretty text-text-secondary">
                        {words.note}
                    </p>
                } else {
                    <div key="skeleton" className="py-0.5">
                        <Skeleton className="h-3.5 w-3/5" />
                    </div>
                }
            }
        </div>
        {
            if words.act {
                <div
                    key="key"
                    id="ai-key"
                    data-ai-key={keyLast or "none"}
                    className="flex shrink-0 items-center justify-between gap-4 text-meta text-text-secondary @max-[30rem]:w-full"
                >
                    {
                        if loading {
                            <Skeleton key="wait" className="h-4 w-32" />
                        } else {
                            <span key="last" className="num">
                                {maker + " key ends in " + keyLast}
                            </span>
                        }
                    }
                    <Button variant="outline" onClick={lambda { onKey() }}>{words.act}</Button>
                </div>
            }
        }
    </section>;
}
