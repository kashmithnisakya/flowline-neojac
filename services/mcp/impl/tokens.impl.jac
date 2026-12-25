impl token_digest(token: str) -> str {
    return hashlib.sha256(token.encode()).hexdigest();
}

impl token_view(row: AccessToken) -> AccessTokenView {
    return AccessTokenView(
        id=jid(row),
        name=row.name,
        scope=row.scope,
        last_four=row.last_four,
        created_at=row.created_at,
        last_used_at=row.last_used_at,
    );
}

impl read_token(token: str) -> AccessToken | None {
    if not token.startswith(TOKEN_PREFIX) or len(token) > 200 {
        return None;
    }
    return find_access_token(token_digest(token));
}

impl touch_token(row: AccessToken) {
    if minutes_since(row.last_used_at) >= TOUCH_MINUTES {
        row.last_used_at = now_iso();
    }
}

impl ListAccessTokens.read with Root entry {
    report [token_view(t) for t in access_tokens_of(jid(here))];
}

impl CreateAccessToken.make with Root entry {
    name = self.name.strip();
    if not name or len(name) > TOKEN_NAME_MAX {
        report refusal("bad_name", "Give the token a name of at most 60 characters.");
        disengage;
    }
    if self.scope not in TOKEN_SCOPES {
        report refusal("bad_scope", "A token is read only, or read and write.");
        disengage;
    }
    if len(access_tokens_of(jid(here))) >= TOKENS_MAX {
        report refusal("too_many", "This workspace has 20 tokens. Revoke one first.");
        disengage;
    }
    token = TOKEN_PREFIX + secrets.token_urlsafe(32);
    row = AccessToken(
        digest=token_digest(token),
        root_jid=jid(here),
        name=name,
        scope=self.scope,
        last_four=token[-4:],
        created_at=now_iso(),
    );
    access_tokens_box() ++> row;
    report {"ok": True, "token": token, "row": vars(token_view(row))};
}

impl RevokeAccessToken.drop with Root entry {
    mine = jid(here);
    for row in access_tokens_of(mine) {
        if jid(row) == self.token_id {
            del row;
            report {"ok": True};
            disengage;
        }
    }
    report {"ok": False};
}
