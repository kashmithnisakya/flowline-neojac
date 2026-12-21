impl StartCard(
    words: AgentsWords,
    provider: str,
    maker: str,
    keyLast: str,
    busy: bool,
    refused: str,
    onStart: Callable[[str], any],
    onKey: Callable[[], any],
) -> JsxElement {
    has shown: bool = False;
    return <section
        className="surface flex shrink-0 flex-col gap-3 border-warning/60 p-4"
        aria-labelledby="ai-state-title"
        data-ai-state={"ready" if keyLast else "no-key"}
    >
        <div>
            <h2 id="ai-state-title" className="section-title">{words.title}</h2>
            <p className="text-ui text-pretty text-text-secondary">
                {words.note + " "}
                <button
                    type="button"
                    aria-expanded={shown}
                    aria-controls="start-sent"
                    className="underline decoration-border-strong underline-offset-[3px] hover:decoration-current"
                    onClick={lambda { shown = not shown; }}
                >What is sent</button>
            </p>
        </div>
        {
            if shown {
                <div key="sent" id="start-sent" className="border-y py-3">
                    <WhatIsSent maker={maker} />
                </div>
            }
        }
        {
            if keyLast {
                <div key="saved" className="flex flex-wrap items-center gap-x-4 gap-y-2">
                    <Button
                        aria-disabled={busy}
                        onClick={lambda {
                            if not busy {
                                onStart("");
                            }
                        }}
                    >{"Starting…" if busy else "Start agents"}</Button>
                    <div className="flex items-center gap-2 text-meta text-text-secondary">
                        <span className="num">{maker + " key ends in " + keyLast}</span>
                        <Button variant="ghost" onClick={lambda { onKey() }}>Change key</Button>
                    </div>
                </div>
            } else {
                <KeyField
                    key="field"
                    provider={provider}
                    label={maker + " API key"}
                    act="Start agents"
                    secretsReady={True}
                    busy={busy}
                    onSave={onStart}
                />
            }
        }
        {
            if refused {
                <div key="refused" role="alert"><ErrorNote message={refused} /></div>
            }
        }
    </section>;
}
