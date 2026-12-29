impl ChatComposer(
    draft: str,
    busy: bool,
    fresh: bool,
    withRepo: bool,
    onDraft: Callable[[str], any],
    onRepo: Callable[[bool], any],
    onSend: Callable[[], any],
) -> JsxElement {
    ready = bool(draft.strip()) and not busy;
    return <div
        className="shrink-0 px-4 pt-2 pb-[max(0.75rem,env(safe-area-inset-bottom))]"
    >
        <div
            data-chat-box="true"
            className="field-halo rounded-2xl border border-input bg-card p-2"
        >
            <GrowText
                data-chat-input="true"
                value={draft}
                placeholder={"Ask about the work" if fresh else "Ask a follow-up"}
                aria-label="Message"
                aria-describedby="chat-keys"
                maxLength={4000}
                readOnly={busy}
                onChange={lambda (e: any) { onDraft(str(e.target.value)); }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and not e.shiftKey and not getattr(e.nativeEvent, "isComposing", False) {
                        e.preventDefault();
                        launch(onSend());
                    }
                }}
                className="max-h-40 min-h-7 overflow-y-auto! p-1 text-ui leading-5 read-only:opacity-60 max-lg:min-h-11 max-md:text-section max-md:leading-6"
            />
            <div className="mt-1 flex items-center justify-between gap-2">
                <div>
                    {
                        if fresh {
                            <button
                                key="repo"
                                type="button"
                                data-chat-repo="true"
                                aria-pressed={withRepo}
                                title="The chat's sandbox clones the project's repository when it starts"
                                onClick={lambda { onRepo(not withRepo); }}
                                className={"h-8 rounded-md px-2 text-meta font-medium hover:bg-bg-hover hover:text-text-primary max-lg:h-11 " + ("text-text-primary" if withRepo else "text-text-secondary")}
                            >{("✓ " if withRepo else "+ ") + "Repository"}</button>
                        }
                    }
                </div>
                <Button
                    size="icon"
                    className="size-8 rounded-xl disabled:bg-muted disabled:text-text-tertiary disabled:opacity-100 max-lg:size-11"
                    aria-label="Send"
                    title="Send (Enter)"
                    disabled={not ready}
                    onClick={lambda { launch(onSend()); }}
                >
                    <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                        <path
                            fill="none"
                            stroke="currentColor"
                            strokeWidth={1.6}
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            d={SEND_PATH}
                        />
                    </svg>
                </Button>
            </div>
        </div>
        <p id="chat-keys" className="mt-2 text-center text-meta text-text-tertiary">
            Enter sends, Shift+Enter starts a new line
        </p>
    </div>;
}
