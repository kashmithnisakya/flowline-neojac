impl AgentsKey(
    runner: str,
    keys: AiKeys | None,
    busy: bool,
    onRunner: Callable[[str], any],
    onStart: Callable[[str, str], any],
) -> JsxElement {
    has shown: bool = False;

    maker = makerOf(runner);
    held = keyOf(keys, runner);
    chat = chatNote(keys, runner);
    terms = keyTerms(str(maker["name"])) + " " + editTerms(runner);
    return <div className="flex flex-col gap-4">
        <RunnerTabs picked={runner} onPick={onRunner} />
        {
            if held is not None {
                <div
                    key="saved"
                    className="flex flex-wrap items-center gap-x-4 gap-y-2"
                >
                    <Button
                        data-setup-act="true"
                        disabled={busy}
                        onClick={lambda { launch(onStart(runner, "")); }}
                    >{"Starting…" if busy else "Start agents"}</Button>
                    <span className="num text-meta text-text-secondary">
                        {str(maker["name"]) + " key ends in " + held.key_last}
                    </span>
                </div>
            } else {
                <KeyField
                    key={"field-" + runner}
                    provider={str(maker["key"])}
                    label={str(maker["name"]) + " API key"}
                    act="Start agents"
                    secretsReady={True}
                    busy={busy}
                    onSave={lambda (key: str) { onStart(runner, key) }}
                />
            }
        }
        <p className="text-meta text-pretty text-text-secondary">
            {terms + " " + (chat + " " if chat else "")}
            <button
                type="button"
                aria-expanded={shown}
                aria-controls="setup-sent"
                className="underline decoration-border-strong underline-offset-[3px] hover:decoration-current"
                onClick={lambda { shown = not shown; }}
            >What is sent</button>
        </p>
        {
            if shown {
                <div key="sent" id="setup-sent" className="border-y py-3">
                    <WhatIsSent />
                </div>
            }
        }
    </div>;
}
