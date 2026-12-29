impl AiState(
    state: str,
    words: AgentsWords,
    maker: str,
    model: str,
    keyLast: str,
    loading: bool,
    onAct: Callable[[], any],
) -> JsxElement {
    stopped = state not in ["", "on"];
    facts = [
        ["Model", model],
        [maker + " key", "ends in " + keyLast if keyLast else ""],
    ];
    return <section
        className={"surface flex min-h-12 shrink-0 flex-wrap items-center gap-x-6 gap-y-3 px-4 py-3" + (" border-warning/60" if stopped else "")}
        aria-labelledby="ai-state-title"
        data-ai-state={state or "unknown"}
    >
        <div className="min-w-0 flex-1 basis-60" aria-busy={state == ""}>
            {
                if state {
                    <h2 key="title" id="ai-state-title" className="section-title">
                        {words.title}
                    </h2>
                } else {
                    <h2
                        key="wait"
                        id="ai-state-title"
                        className="flex h-6 items-center"
                    >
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
                    className="flex shrink-0 flex-wrap items-center justify-between gap-x-4 gap-y-3 @min-[30rem]:gap-x-6 @max-[30rem]:w-full"
                >
                    <dl className="flex gap-4 @min-[30rem]:gap-6">
                        {
                            for f in facts {
                                <div key={f[0]} data-ai-fact={f[0]}>
                                    <dt className="text-meta text-text-secondary">
                                        {f[0]}
                                    </dt>
                                    <dd className="num text-ui font-medium">
                                        {
                                            if loading or not f[1] {
                                                <Skeleton
                                                    key="wait"
                                                    className="my-0.5 h-4 w-20"
                                                />
                                            } else {
                                                <span key="said">{f[1]}</span>
                                            }
                                        }
                                    </dd>
                                </div>
                            }
                        }
                    </dl>
                    <Button id="ai-act" variant="outline" onClick={lambda { onAct() }}>
                        {words.act}
                    </Button>
                </div>
            }
        }
    </section>;
}
