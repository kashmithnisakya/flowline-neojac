impl StartCard(
    runner: str,
    keys: AiKeys,
    busy: bool,
    refused: str,
    onStart: Callable[[str, str], any],
    onKey: Callable[[str], any],
) -> JsxElement {
    has shown: bool = False,
        picked: str = runner;

    held = keyOf(keys, picked);
    maker = str(makerOf(picked)["name"]);
    state = "ready" if held is not None else "no-key";
    words = agentsWords(state, picked, 0, 0, 0, 0);
    chat = chatNote(keys, picked);
    return <section
        className="surface flex shrink-0 flex-col gap-3 border-warning/60 p-4"
        aria-labelledby="ai-state-title"
        data-ai-state={state}
    >
        <div>
            <h2 id="ai-state-title" className="section-title">{words.title}</h2>
            <p className="text-ui text-pretty text-text-secondary">
                {words.note + " " + (chat + " " if chat else "")}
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
                    <WhatIsSent />
                </div>
            }
        }
        <div className="flex flex-wrap items-end gap-x-4 gap-y-3">
            <RunnerTabs picked={picked} onPick={lambda (key: str) { picked = key; }} />
            {
                if held is not None {
                    <div
                        key="saved"
                        className="flex flex-wrap items-center gap-x-4 gap-y-2"
                    >
                        <Button
                            aria-disabled={busy}
                            onClick={lambda {
                                if not busy {
                                    onStart(picked, "");
                                }
                            }}
                        >{"Starting…" if busy else "Start agents"}</Button>
                        <div
                            className="flex items-center gap-2 text-meta text-text-secondary"
                        >
                            <span className="num">
                                {maker + " key ends in " + held.key_last}
                            </span>
                            <Button
                                variant="ghost"
                                onClick={lambda { onKey(picked) }}
                            >Change key</Button>
                        </div>
                    </div>
                } else {
                    <div key={"field-" + picked} className="min-w-0 flex-1 basis-80">
                        <KeyField
                            provider={str(makerOf(picked)["key"])}
                            label={maker + " API key"}
                            act="Start agents"
                            secretsReady={True}
                            busy={busy}
                            onSave={lambda (key: str) { onStart(picked, key) }}
                        />
                    </div>
                }
            }
        </div>
        {
            if refused {
                <div key="refused" role="alert"><ErrorNote message={refused} /></div>
            }
        }
    </section>;
}
