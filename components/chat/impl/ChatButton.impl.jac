impl ChatButton(className: str = "") -> JsxElement {
    has open: bool = chatShown();

    def seen(e: any) {
        open = bool(e.detail.open);
    }

    useEffect(
        lambda -> any {
            w: any = window;
            w.addEventListener(CHAT_STATE_EVENT, seen);
            return lambda { w.removeEventListener(CHAT_STATE_EVENT, seen); };
        },
        [],
    );
    return <button
        type="button"
        data-chat-launcher="true"
        aria-pressed={open}
        title={keyHint("Close the chat" if open else "Open the chat", "mod+/")}
        onClick={lambda { flipChat(); }}
        className={"hidden h-8 shrink-0 items-center gap-2 rounded-md border bg-card px-3 text-ui font-medium text-ai hover:bg-bg-hover aria-pressed:bg-bg-selected lg:inline-flex " + className}
    ><AiMark />
        Chat
        <span className="kbd">{modKey() + "/"}</span></button>;
}
