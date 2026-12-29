impl openChat(prompt: str = "") {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, CHAT_EVENT, {"detail": {"prompt": prompt}}));
}

impl flipChat {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, CHAT_FLIP_EVENT));
}

impl chatShown -> bool {
    return bool(document.querySelector("[data-chat-panel]"));
}

impl tellChatShown(open: bool) {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, CHAT_STATE_EVENT, {"detail": {"open": open}}));
}

impl keptChat -> str {
    try {
        return str(localStorage.getItem(CHAT_KEY) or "");
    } except Exception as e {
        return "";
    }
}

impl keepChat(chatId: str) {
    try {
        if chatId {
            localStorage.setItem(CHAT_KEY, chatId);
        } else {
            localStorage.removeItem(CHAT_KEY);
        }
    } except Exception as e {
        return;
    }
}

impl chatState(chat: ChatView | None) -> str {
    if chat is None or not chat.id {
        return "new";
    }
    if chat.answered >= len(chat.asks) {
        return "ready";
    }
    if chat.status == "queued" or not chat.ready {
        return "starting";
    }
    return "answering";
}

impl endText(status: str) -> str {
    if status == "end_turn" {
        return "";
    }
    if status == "cancelled" {
        return "Stopped.";
    }
    if status == "time_limit" {
        return "Stopped at its time limit.";
    }
    if status == "max_tokens" {
        return "The model ran out of room for its answer.";
    }
    if status == "refusal" {
        return "The model refused this.";
    }
    return "The agent stopped early.";
}

impl chatTurns(chat: ChatView, rows: list[RunEventView]) -> list[ChatTurn] {
    ends: dict[str, str] = {};
    for r in rows {
        if r.kind == "turn" {
            ends[r.ref] = r.status;
        }
    }
    out: list[ChatTurn] = [];
    count = len(chat.asks);
    for i in range(count) {
        a = chat.asks[i];
        upto = chat.asks[i + 1].after if i + 1 < count else LATER;
        mine = [
            r
            for r in rows
            if r.first_seq > a.after
                and r.first_seq <= upto
                and r.kind != "turn"
                and r.kind != "plan"
        ];
        heard = str(a.n);
        end = a.end or (endText(ends[heard]) if heard in ends else "");
        out.append(
            ChatTurn(
                ask=a,
                moments=[m for m in timeline(mine) if m.kind != "attempt"],
                end=end,
                over=a.n <= chat.answered,
            ),
        );
    }
    return out;
}

impl replyOf(result: any) -> ChatReply {
    if not result or not result.reports or len(result.reports) == 0 {
        return ChatReply(ok=False, message="The chat is not available right now.");
    }
    said: dict[str, any] = result.reports[0];
    if "ok" in said and said["ok"] and "chat" in said {
        return ChatReply(ok=True, chat=decode[ChatView](said["chat"]));
    }
    why = str(said["message"]) if "message" in said else "";
    return ChatReply(ok=False, message=why or "The chat is not available right now.");
}

impl chatAfter(chatId: str, after: int) -> ChatPage | None {
    try {
        result = await (
            root spawn ListChatEvents(
                chat_id=chatId, after=after, page_size=CHAT_EVENTS_AT_ONCE
            )
        );
        if not result.reports or len(result.reports) == 0 {
            return None;
        }
        said: dict[str, any] = result.reports[0];
        if "chat" not in said {
            return None;
        }
        return decode[ChatPage](said);
    } except Exception as e {
        return None;
    }
}

impl startChat(text: str, projectId: str, withRepo: bool) -> ChatReply {
    try {
        return replyOf(
            await (
                root spawn StartChat(
                    text=text, project_id=projectId, with_repo=withRepo
                )
            ),
        );
    } except Exception as e {
        return replyOf(None);
    }
}

impl sendChat(chatId: str, text: str) -> ChatReply {
    try {
        return replyOf(await (root spawn SendChat(chat_id=chatId, text=text)));
    } except Exception as e {
        return replyOf(None);
    }
}

impl stopChat(chatId: str) -> ChatReply {
    try {
        return replyOf(await (root spawn StopChat(chat_id=chatId)));
    } except Exception as e {
        return replyOf(None);
    }
}

impl changedTasks(rows: list[RunEventView]) -> bool {
    for r in rows {
        if r.kind == "step"
            and r.status == "completed"
            and (
                "create_task" in r.title
                or "update_task" in r.title
                or "move_task" in r.title
            )
        {
            return True;
        }
    }
    return False;
}

impl tellTasksChanged {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:refresh"));
    recountProjects();
}

impl listChats -> list[ChatLine] {
    try {
        result = await (root spawn ListChats());
        if not result.reports or len(result.reports) == 0 {
            return [];
        }
        return decode[list[ChatLine]](result.reports[0]);
    } except Exception as e {
        return [];
    }
}
