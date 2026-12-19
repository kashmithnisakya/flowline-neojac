impl ChatHead(
    title: any,
    agent: str,
    working: bool,
    listing: bool,
    roomy: bool,
    onHistory: Callable[[], any],
    onNew: Callable[[], any],
    onClose: Callable[[], any],
) -> JsxElement {
    tall = "h-10 px-3" if roomy else "";
    return <div className="flex h-12 shrink-0 items-center gap-2 border-b pr-2 pl-4">
        <AiMark running={working} />
        <div className="min-w-0 flex-1">
            {title}
            <p className="truncate text-meta text-muted-foreground">{agent}</p>
        </div>
        <Button
            variant="ghost"
            size="sm"
            data-chat-history="true"
            aria-pressed={listing}
            className={"text-muted-foreground " + tall}
            onClick={lambda { onHistory() }}
        >
            History
        </Button>
        <Button
            variant="ghost"
            size="sm"
            data-chat-new="true"
            className={"text-muted-foreground " + tall}
            onClick={lambda { onNew() }}
        >
            New
        </Button>
        <Button
            variant="ghost"
            size="icon-sm"
            className={"size-10" if roomy else ""}
            aria-label="Close the chat"
            title="Close (Esc)"
            onClick={lambda { onClose() }}
        >
            <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                <path
                    fill="none"
                    stroke="currentColor"
                    strokeWidth={1.6}
                    strokeLinecap="round"
                    d={CLOSE_PATH}
                />
            </svg>
        </Button>
    </div>;
}
