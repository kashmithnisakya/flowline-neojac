impl AiState(
    enabled: bool, enabledAt: str, known: bool, loading: bool, onChanged: Callable[[], any]
) -> JsxElement {
    since = ("since " + prettyDay(enabledAt[:10])) if enabled and enabledAt and not loading else "";
    return <section
        className="surface flex min-h-12 items-center gap-3 bg-bg-elevated px-4 py-2"
        aria-labelledby="ai-state-title"
        data-ai-state={("on" if enabled else "off") if known else "unknown"}
    >
        <AiMark />
        <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-baseline gap-x-2">
                {
                    if known {
                        <h2 key="title" id="ai-state-title" className="text-ui font-semibold">
                            {"AI is on" if enabled else "AI is off"}
                        </h2>
                    } else {
                        <h2 key="wait" id="ai-state-title" className="flex h-5 items-center">
                            <span className="sr-only">AI</span>
                            <Skeleton className="h-4 w-16" />
                        </h2>
                    }
                }
                {
                    if since {
                        <span key="since" className="meta">{since}</span>
                    }
                }
            </div>
            {
                if known {
                    <p key="note" id="ai-state-note" className="text-meta text-text-secondary">
                        {NOTE_ON if enabled else NOTE_OFF}
                    </p>
                } else {
                    <div key="wait" className="py-0.5" aria-busy="true">
                        <Skeleton className="h-3.5 w-3/5" />
                    </div>
                }
            }
        </div>
        <AiSwitch
            enabled={enabled}
            loading={loading}
            describedBy="ai-state-note"
            onChanged={onChanged}
        />
    </section>;
}
