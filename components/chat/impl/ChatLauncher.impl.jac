impl ChatLauncher(open: bool, onOpen: Callable[[], any]) -> JsxElement {
    if open {
        return <span hidden={True} />;
    }
    return <button
        type="button"
        data-chat-launcher="true"
        title={keyHint("Open the chat", "mod+/")}
        onClick={lambda { onOpen() }}
        className="fixed right-6 bottom-6 z-30 hidden h-8 items-center gap-2 rounded-md border bg-card px-3 text-ui font-medium text-ai shadow-lg hover:bg-bg-hover lg:flex"
    ><AiMark />
        Chat
        <span className="kbd">{modKey() + "/"}</span></button>;
}
