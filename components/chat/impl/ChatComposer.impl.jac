impl ChatComposer(
    draft: str,
    busy: bool,
    fresh: bool,
    withRepo: bool,
    onDraft: Callable[[str], any],
    onRepo: Callable[[bool], any],
    onSend: Callable[[], any],
) -> JsxElement {
    return <div
        className="shrink-0 grid border-t px-4 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]"
    >
        <div className="flex items-center gap-2">
            <input
                data-chat-input="true"
                value={draft}
                placeholder="Ask about the work"
                aria-label="Message"
                maxLength={4000}
                readOnly={busy}
                onChange={lambda (e: any) { onDraft(str(e.target.value)); }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and not getattr(e.nativeEvent, "isComposing", False) {
                        e.preventDefault();
                        launch(onSend());
                    }
                }}
                className="h-8 min-w-0 flex-1 rounded-md border border-input bg-card px-2 text-ui placeholder:text-subtle focus-visible:outline-offset-[-1px] read-only:opacity-60"
            />
            {
                if fresh {
                    <button
                        key="repo"
                        type="button"
                        data-chat-repo="true"
                        aria-pressed={withRepo}
                        title="The chat's sandbox clones the project's repository when it starts"
                        onClick={lambda { onRepo(not withRepo); }}
                        className={"toolbar-filter shrink-0 max-lg:min-h-11" + (" text-text-primary" if withRepo else "")}
                        data-active={"true" if withRepo else None}
                    >{("✓ " if withRepo else "+ ") + "Repository"}</button>
                }
            }
            <Button
                variant="outline"
                size="icon"
                className="size-8 max-lg:size-11"
                aria-label="Send"
                title="Send (Enter)"
                disabled={busy or not draft.strip()}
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
    </div>;
}
