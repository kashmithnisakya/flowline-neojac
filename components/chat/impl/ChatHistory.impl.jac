impl ChatHistory(
    chats: list[ChatLine],
    loaded: bool,
    current: str,
    onPick: Callable[[str], any],
    agent: str = "",
) -> JsxElement {
    said = "Loading the chats…"
        if not loaded
        else ("No chats yet." if len(chats) == 0 else "");
    return <div className="grid gap-3">
        {
            if said {
                <p key="said" className="text-meta text-muted-foreground">{said}</p>
            } else {
                <ul
                    key="list"
                    data-chat-list="true"
                    className="grid gap-1"
                    aria-label="Chats"
                >
                    {
                        for c in chats {
                            <li key={c.id}>
                                <button
                                    type="button"
                                    aria-current={"true" if c.id == current else None}
                                    onClick={lambda { onPick(c.id) }}
                                    className="grid w-full gap-1 rounded-md px-2 py-2 text-left hover:bg-bg-hover aria-[current]:bg-muted"
                                >
                                    <span className="truncate text-ui font-medium">
                                        {c.title or "A chat"}
                                    </span>
                                    <span className="text-meta text-muted-foreground">
                                        {prettyDay(c.last_at[:10])
                                            + (" · " + c.repo if c.repo else "")}
                                    </span>
                                </button>
                            </li>
                        }
                    }
                </ul>
            }
        }
        {
            if agent {
                <p
                    key="agent"
                    data-chat-agent="true"
                    className="text-meta text-muted-foreground"
                >{"Every chat runs on " + agent + "."}</p>
            }
        }
    </div>;
}
