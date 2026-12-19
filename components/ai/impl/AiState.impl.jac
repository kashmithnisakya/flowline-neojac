impl AiState(
    enabled: bool, enabledAt: str, known: bool, loading: bool, onChanged: Callable[[], any]
) -> JsxElement {
    since = ("since " + prettyDay(enabledAt[:10])) if enabled and enabledAt and not loading else "";
    return <section
        className="surface grid grid-cols-[auto_minmax(0,38rem)_auto] items-center justify-start gap-x-3 gap-y-2 bg-bg-elevated p-4"
        aria-labelledby="ai-state-title"
        data-ai-state={("on" if enabled else "off") if known else "unknown"}
    >
        <AiMark large={True} />
        <div className="flex min-w-0 flex-wrap items-baseline gap-x-2">
            {
                if known {
                    <h2
                        key="title"
                        id="ai-state-title"
                        className="text-section leading-[22px] font-semibold"
                    >{"AI is on" if enabled else "AI is off"}</h2>
                } else {
                    <h2 key="wait" id="ai-state-title" className="flex h-[22px] items-center">
                        <span className="sr-only">AI</span>
                        <Skeleton className="h-[18px] w-20" />
                    </h2>
                }
            }
            {
                if since {
                    <span key="since" className="meta">{since}</span>
                }
            }
        </div>
        <AiSwitch
            enabled={enabled}
            loading={loading}
            describedBy="ai-state-note"
            onChanged={onChanged}
        />
        <div className="col-span-3 min-w-0 sm:col-span-1 sm:col-start-2">
            {
                if known {
                    <p
                        key="note"
                        id="ai-state-note"
                        className="max-w-[66ch] text-reading leading-[22px] text-text-secondary"
                    >{NOTE_ON if enabled else NOTE_OFF}</p>
                } else {
                    <div key="wait" className="relative max-w-[66ch]" aria-busy="true">
                        <p className="invisible text-reading leading-[22px]" aria-hidden="true">
                            {NOTE_OFF}
                        </p>
                        <div className="absolute inset-0 grid content-start gap-1.5 py-[3px]">
                            <Skeleton className="h-4 w-full" />
                            <Skeleton className="h-4 w-3/5" />
                        </div>
                    </div>
                }
            }
        </div>
    </section>;
}
