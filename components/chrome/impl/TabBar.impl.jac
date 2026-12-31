impl TabBar(
    path: str, chatOpen: bool, settingsOpen: bool, onChat: Callable[[], any]
) -> JsxElement {
    overview = isCurrent(path, "/overview");
    project = (
        isCurrent(path, "/board")
        or isCurrent(path, "/flowlines")
        or isCurrent(path, "/roadmap")
        or isCurrent(path, "/project")
    );
    more = settingsOpen or isCurrent(path, "/ai");
    overview = overview and not settingsOpen;
    return <nav
        aria-label="Pages"
        className="fixed inset-x-0 bottom-0 z-40 grid grid-cols-4 border-t bg-card pb-[env(safe-area-inset-bottom)] lg:hidden"
    >
        <Link
            to="/overview"
            aria-current={"page" if overview else None}
            className={TAB + (TAB_ON if overview else TAB_OFF)}
        ><PageIcon name="overview" size={20} />
                Overview
            </Link>
        <Link
            to="/board"
            aria-current={"page" if project else None}
            className={TAB + (TAB_ON if project else TAB_OFF)}
        ><PageIcon name="board" size={20} />
                Project
            </Link>
        <button
            type="button"
            data-chat-trigger="true"
            aria-pressed={chatOpen}
            title={keyHint("Open the chat", "mod+/")}
            onClick={onChat}
            className={TAB + "font-medium text-ai"}
        ><AiMark className="size-5!" />
                Chat
            </button>
        <button
            type="button"
            data-settings-open="true"
            aria-haspopup="dialog"
            aria-current={"page" if more else None}
            className={TAB + (TAB_ON if more else TAB_OFF)}
            onClick={lambda { openSettings("", ""); }}
        ><PageIcon name="more" size={20} />
                More
            </button>
    </nav>;
}
