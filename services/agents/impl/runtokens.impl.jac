impl make_run_tokens(
    run_jid: str, root_jid: str, expires_at: str, scopes: list[str] = RUN_TOKEN_SCOPES
) -> dict[str, str] {
    void_run_tokens(run_jid);
    made: dict[str, str] = {};
    for scope in scopes {
        token = RUN_TOKEN_PREFIX + secrets.token_urlsafe(32);
        run_tokens_box() ++> RunToken(
            digest=token_digest(token),
            run_jid=run_jid,
            root_jid=root_jid,
            scope=scope,
            expires_at=expires_at,
        );
        made[scope] = token;
    }
    return made;
}

impl read_run_token(token: str, scope: str) -> RunToken | None {
    if not token.startswith(RUN_TOKEN_PREFIX) or len(token) > 200 {
        return None;
    }
    row = find_run_token(token_digest(token));
    return row if row is not None and row.scope == scope else None;
}

impl open_run(holder: Root, run_jid: str) -> AgentRun | None {
    run = resolve(run_jid);
    if isinstance(run, AgentRun) and owned(holder, run) and run.status in OPEN_RUN {
        return run;
    }
    return None;
}

impl open_chat(holder: Root, chat_jid: str) -> ChatSession | None {
    chat = resolve(chat_jid);
    if isinstance(chat, ChatSession)
        and owned(holder, chat)
        and chat.status == "running"
    {
        return chat;
    }
    return None;
}
