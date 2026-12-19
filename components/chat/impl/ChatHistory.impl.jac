impl ChatHistory(
    chats: list[ChatLine], loaded: bool, current: str, onPick: Callable[[str], any]
) -> JsxElement {
    if not loaded {
        return <p className="text-meta text-muted-foreground">Loading the chats…</p>;
    }
    if len(chats) == 0 {
        return <p className="text-meta text-muted-foreground">No chats yet.</p>;
    }
    return <ul data-chat-list="true" className="grid gap-1" aria-label="Chats">
        {
            for c in chats {
                <li key={c.id}>
                    <button
                        type="button"
                        aria-current={"true" if c.id == current else None}
                        onClick={lambda { onPick(c.id) }}
                        className="grid w-full gap-1 rounded-md px-2 py-2 text-left hover:bg-bg-hover aria-[current]:bg-muted"
                    >
                        <span className="truncate text-ui font-medium">{c.title or "A chat"}</span>
                        <span className="text-meta text-muted-foreground">
                            {prettyDay(c.last_at[:10]) + (" · " + c.repo if c.repo else "")}
                        </span>
                    </button>
                </li>
            }
        }
    </ul>;
}
