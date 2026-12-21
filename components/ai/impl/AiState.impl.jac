impl AiState(
    enabled: bool,
    enabledAt: str,
    known: bool,
    loading: bool,
    running: bool,
    keyLast: str,
    onAddKey: Callable[[], any],
    onChanged: Callable[[], any],
) -> JsxElement {
    title = "Your agents run on Claude" if running else ("AI is on" if enabled else "AI is off");
    since = ("since " + prettyDay(enabledAt[:10])) if enabled and enabledAt and not loading else "";
    return <section
        className="surface flex min-h-12 shrink-0 flex-wrap items-center gap-x-4 gap-y-2 px-4 py-3"
        aria-labelledby="ai-state-title"
        data-ai-state={("on" if enabled else "off") if known else "unknown"}
    >
        <div className="min-w-0 flex-1 basis-60">
            <div className="flex flex-wrap items-baseline gap-x-2">
                {
                    if known {
                        <h2 key="title" id="ai-state-title" className="section-title">{title}</h2>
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
                    <p
                        key="note"
                        id="ai-state-note"
                        className="text-meta text-pretty text-text-secondary"
                    >{NOTE_ON if enabled else NOTE_OFF}</p>
                } else {
                    <div key="wait" className="py-0.5" aria-busy="true">
                        <Skeleton className="h-3.5 w-3/5" />
                    </div>
                }
            }
        </div>
        <div className="flex shrink-0 items-center justify-between gap-4 @max-[30rem]:w-full">
            <div
                id="ai-key"
                data-ai-key={keyLast or "none"}
                className="flex items-center gap-4 text-meta text-text-secondary"
            >
                {
                    if loading {
                        <Skeleton key="wait" className="h-4 w-32" />
                    } elif keyLast {
                        <span key="last" className="num">{"Anthropic key ending " + keyLast}</span>
                    } else {
                        <span key="none">No Anthropic key yet</span>
                    }
                }
                {
                    if not loading and not keyLast {
                        <Button
                            key="add"
                            variant="outline"
                            size="sm"
                            tabIndex={0}
                            onClick={lambda { onAddKey() }}
                        >Add a key</Button>
                    }
                }
            </div>
            <AiSwitch
                enabled={enabled}
                loading={loading}
                describedBy="ai-state-note"
                onChanged={onChanged}
            />
        </div>
    </section>;
}
