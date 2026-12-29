impl app_id -> str {
    return os.environ.get("GITHUB_APP_ID") or "";
}

impl app_slug -> str {
    return os.environ.get("GITHUB_APP_SLUG") or "";
}

impl oauth_client -> list[str] {
    return [
        os.environ.get("GITHUB_APP_CLIENT_ID") or "",
        os.environ.get("GITHUB_APP_CLIENT_SECRET") or "",
    ];
}

impl private_key -> str {
    raw = os.environ.get("GITHUB_APP_PRIVATE_KEY") or "";
    if not raw {
        return "";
    }
    if "BEGIN" not in raw {
        try {
            raw = base64.b64decode(raw).decode("utf-8");
        } except Exception {
            return "";
        }
    }
    return raw.replace("\\n", "\n");
}

impl missing_config -> list[str] {
    gaps: list[str] = [];
    if not app_id() {
        gaps.append("GITHUB_APP_ID");
    }
    if not private_key() {
        gaps.append("GITHUB_APP_PRIVATE_KEY");
    }
    if not app_slug() {
        gaps.append("GITHUB_APP_SLUG");
    }
    pair = oauth_client();
    if not pair[0] {
        gaps.append("GITHUB_APP_CLIENT_ID");
    }
    if not pair[1] {
        gaps.append("GITHUB_APP_CLIENT_SECRET");
    }
    return gaps;
}

impl install_url(state: str) -> str {
    slug = app_slug();
    if not slug {
        return "";
    }
    return GITHUB_WEB + "/apps/" + slug + "/installations/new?state=" + state;
}

impl new_state -> str {
    return secrets.token_urlsafe(24) as str;
}

impl app_jwt -> str {
    key = private_key();
    if not key or not app_id() {
        return "";
    }
    now = int(time.time());
    payload: dict[str, any] = {"iat": now - 60, "exp": now + 540, "iss": app_id()};
    try {
        return jwt.encode(payload, key, algorithm="RS256") as str;
    } except Exception {
        return "";
    }
}

impl held_jwt -> str {
    with APP_JWT as held {
        return held.signed if time.time() - held.made < JWT_FRESH + 120.0 else "";
    }
}

impl keep_app_jwt {
    now = time.time();
    with APP_JWT as held {
        if held.signed and now - held.made < JWT_FRESH {
            return;
        }
    }
    signed = app_jwt();
    with APP_JWT as held {
        held.signed = signed;
        held.made = now if signed else 0.0;
    }
}

impl installation_token(installation_id: int) -> str {
    key = str(installation_id);
    now = time.time();
    held = TOKEN_CACHE.snapshot();
    if key in held and held[key][1] > now + 60.0 {
        return held[key][0];
    }
    signed = held_jwt();
    if not signed {
        return "";
    }
    resp = http_call(
        "POST",
        GITHUB_API + "/app/installations/" + key + "/access_tokens",
        {
            "Authorization": "Bearer " + signed,
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
        },
        b"",
    );
    if resp.status != 201 {
        return "";
    }
    body = json_of(resp.text);
    token = str(body.get("token") or "") if isinstance(body, dict) else "";
    if not token {
        return "";
    }
    TOKEN_CACHE[key] = (token, now + 3300.0);
    return token;
}

impl installation_contents(installation_id: int) -> str {
    signed = held_jwt();
    if not signed {
        return "";
    }
    resp = http_call(
        "GET",
        GITHUB_API + "/app/installations/" + str(installation_id),
        {
            "Authorization": "Bearer " + signed,
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
        },
    );
    if resp.status == 404 {
        return "gone";
    }
    if resp.status != 200 {
        return "";
    }
    body: any = json_of(resp.text);
    return contents_of(body.get("permissions") if isinstance(body, dict) else None);
}

impl repo_token(installation_id: int, full_name: str, write: bool) -> dict[str, any] {
    wanted = "write" if write else "read";
    signed = held_jwt();
    if not signed {
        return {"ok": False, "refused": True, "contents": "", "why": NO_APP};
    }
    resp = http_call(
        "POST",
        GITHUB_API + "/app/installations/" + str(installation_id) + "/access_tokens",
        {
            "Authorization": "Bearer " + signed,
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
            "Content-Type": "application/json",
        },
        json.dumps({
            "repositories": [full_name.split("/", 1)[-1]],
            "permissions": {"contents": wanted},
        }).encode(),
    );
    if resp.status == 0 {
        return {"ok": False, "refused": False, "contents": "", "why": NO_ANSWER};
    }
    status = resp.status;
    body: any = json_of(resp.text);
    token = str(body.get("token") or "") if isinstance(body, dict) else "";
    if status == 201 and token {
        return {
            "ok": True,
            "token": token,
            "expires_at": str(body.get("expires_at") or ""),
            "contents": wanted,
        };
    }
    said = str(body.get("message") or "") if isinstance(body, dict) else "";
    if status >= 500 or status == 429 or status == 201 or "rate limit" in said.lower() {
        log().warning(
            "github: no token for one repository, GitHub answered " + str(status)
        );
        return {"ok": False, "refused": False, "contents": "", "why": NO_ANSWER};
    }
    held = installation_contents(installation_id);
    log().warning(
        "github: installation "
            + str(installation_id)
            + " refused a token for one repository with "
            + str(status)
            + ", its contents permission is "
            + (held or "unknown"),
    );
    if held == "gone" {
        return {"ok": False, "refused": True, "contents": "", "why": APP_GONE};
    }
    if held == "none" or (write and held == "read") {
        return {"ok": False, "refused": True, "contents": held, "why": NO_CONTENTS};
    }
    return {
        "ok": False,
        "refused": True,
        "contents": held,
        "why": "GitHub would not give a token for "
            + full_name
            + ": the repository is not in the App's installation, or it was renamed or "
                "moved.",
    };
}

impl contents_of(permissions: any) -> str {
    if not isinstance(permissions, dict) {
        return "";
    }
    held = str(permissions.get("contents") or "none");
    return held if held in ["read", "write"] else "none";
}

impl forget_installation(installation_id: int) {
    try {
        TOKEN_CACHE.pop(str(installation_id));
    } except KeyError {}
}

impl bot_login -> str {
    slug = app_slug();
    return slug + "[bot]" if slug else "";
}

impl bot_author(installation_id: int) -> dict[str, str] {
    login = bot_login();
    if not login {
        return {};
    }
    if login not in BOT_IDS.snapshot() {
        token = installation_token(installation_id);
        found = gh_request(token, "GET", "/users/" + quote(login, safe=""));
        seen: any = found.get("data") if found["ok"] else None;
        if isinstance(seen, dict) and int(seen.get("id") or 0) > 0 {
            BOT_IDS[login] = int(seen["id"]);
        }
    }
    held = BOT_IDS.snapshot().get(login, 0);
    return {
        "name": login,
        "email": (str(held) + "+" if held else "")
            + login
            + "@users.noreply.github.com",
    };
}

impl review_notes(installation_id: int, full_name: str, number: int) -> dict[str, any] {
    token = installation_token(installation_id);
    if not token {
        return {"ok": False, "text": ""};
    }
    path = "/repos/" + full_name + "/pulls/" + str(number);
    reviews = gh_request(token, "GET", path + "/reviews", {"per_page": 100});
    inline = gh_request(token, "GET", path + "/comments", {"per_page": 100});
    if not reviews["ok"] or not inline["ok"] {
        return {"ok": False, "text": ""};
    }
    rows: list[list[str]] = [];
    for (found, on_code) in [(reviews.get("data"), False), (inline.get("data"), True)] {
        for row in found if isinstance(found, list) else [] {
            said = note_line(row, on_code) if isinstance(row, dict) else "";
            if said {
                rows.append([
                    str(row.get("submitted_at") or row.get("created_at") or ""),
                    said,
                ]);
            }
        }
    }
    kept: list[str] = [];
    size = 0;
    for row in sorted(rows, reverse=True) {
        if size + len(row[1]) > REVIEW_CHARS {
            break;
        }
        kept.insert(0, row[1]);
        size = size + len(row[1]);
    }
    return {"ok": True, "text": "\n\n---\n\n".join(kept)};
}

impl note_line(row: dict[str, any], inline: bool) -> str {
    who: any = row.get("user");
    login = str(who.get("login") or "") if isinstance(who, dict) else "";
    body = str(row.get("body") or "").strip();
    if not body
        or str(row.get("author_association") or "") not in WRITERS
        or (isinstance(who, dict) and who.get("type") == "Bot")
    {
        return "";
    }
    if not inline {
        state = str(row.get("state") or "").replace("_", " ").lower();
        return "A review (" + state + ") by " + login + ":\n\n" + body;
    }
    if row.get("position") is None {
        return "";
    }
    line = row.get("line") or row.get("original_line") or "";
    return "On "
        + str(row.get("path") or "")
        + " line "
        + str(line)
        + ", "
        + login
        + ":\n\n"
        + body;
}

impl open_pull(
    installation_id: int,
    full_name: str,
    head: str,
    base: str,
    title: str,
    body: str,
    label: str,
) -> dict[str, any] {
    token = installation_token(installation_id);
    if not token {
        return {
            "ok": False,
            "why": "GitHub did not give a token for the installation.",
        };
    }
    path = "/repos/" + full_name + "/pulls";
    made = gh_request(
        token,
        "POST",
        path,
        None,
        {"title": title, "head": head, "base": base, "body": body, "draft": False},
    );
    pr: any = made.get("data") if made["ok"] else None;
    if not made["ok"] and made.get("status") == 422 {
        owner = full_name.split("/", 1)[0];
        found = gh_request(
            token,
            "GET",
            path,
            {"head": owner + ":" + head, "state": "all", "per_page": 5},
        );
        rows: any = found.get("data") if found["ok"] else None;
        if isinstance(rows, list) and rows {
            pr = rows[0];
        }
    }
    if not isinstance(pr, dict) or int(pr.get("number") or 0) <= 0 {
        said = str(made.get("message") or made.get("error") or "no answer");
        log().warning(
            "pull request for " + full_name + " " + head + " not opened: " + said
        );
        return {
            "ok": False,
            "why": "GitHub did not open the pull request: " + said + ".",
        };
    }
    number = int(pr["number"]);
    labels: list[str] = [];
    if label {
        put = gh_request(
            token,
            "POST",
            "/repos/" + full_name + "/issues/" + str(number) + "/labels",
            None,
            {"labels": [label]},
        );
        if put["ok"] {
            labels.append(label);
        } else {
            log().warning(
                "label " + label + " not put on " + full_name + " #" + str(number)
            );
        }
    }
    onto: any = pr.get("base");
    return {
        "ok": True,
        "number": number,
        "url": str(pr.get("html_url") or ""),
        "base": str(onto.get("ref") or base) if isinstance(onto, dict) else base,
        "labels": labels,
    };
}

impl lease_owner -> str {
    return socket.gethostname() + ":" + str(os.getpid());
}

impl acquire_sync_lease(root_jid: str, owner: str, ttl_seconds: int) -> bool {
    if not root_jid {
        return False;
    }
    return acquire_lease(SYNC_LEASE + root_jid, ttl_seconds, owner);
}

impl release_sync_lease(root_jid: str, owner: str) {
    release_lease(SYNC_LEASE + root_jid, owner);
}

impl clock -> float {
    return time.monotonic() as float;
}

impl safe_error(status: int, body: any) -> dict[str, any] {
    code = "request_failed";
    if status == 401 {
        code = "unauthorized";
    } elif status == 403 {
        code = "forbidden";
    } elif status == 404 {
        code = "not_found";
    } elif status == 422 {
        code = "invalid";
    }
    message = "";
    if isinstance(body, dict) {
        message = str(body.get("message") or "");
    }
    return {"ok": False, "status": status, "error": code, "message": message};
}

impl gh_request(
    token: str,
    method: str,
    path: str,
    params: dict[str, any] | None = None,
    payload: dict[str, any] | None = None,
) -> dict[str, any] {
    query: dict[str, any] = {};
    body_out: dict[str, any] = {};
    if params {
        query = params;
    }
    if payload {
        body_out = payload;
    }
    if not token {
        return {
            "ok": False,
            "status": 0,
            "error": "not_connected",
            "message": "GitHub is not connected.",
        };
    }
    headers = {
        "Authorization": "Bearer " + token,
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    };
    url = GITHUB_API + path;
    sent: bytes | None = None;
    if method in ["POST", "PATCH", "PUT"] {
        headers["Content-Type"] = "application/json";
        sent = json.dumps(body_out).encode();
    } elif method == "GET" and query {
        url = url + "?" + urlencode(query, doseq=True);
    }
    resp = http_call(method, url, headers, sent);
    if resp.status == 0 {
        return {
            "ok": False,
            "status": 0,
            "error": "network",
            "message": "Could not reach GitHub.",
        };
    }
    status = resp.status;
    parsed = json_of(resp.text);
    if status == 403 and resp.remaining == "0" {
        return {
            "ok": False,
            "status": 403,
            "error": "rate_limited",
            "message": "GitHub rate limit reached. Try again shortly.",
        };
    }
    if status < 200 or status >= 300 {
        return safe_error(status, parsed);
    }
    return {"ok": True, "status": status, "data": parsed};
}

impl exchange_code(code: str) -> str {
    pair = oauth_client();
    if not pair[0] or not pair[1] or not code {
        return "";
    }
    resp = http_call(
        "POST",
        GITHUB_WEB + "/login/oauth/access_token",
        {
            "Accept": "application/json",
            "Content-Type": "application/x-www-form-urlencoded",
        },
        urlencode({
            "client_id": pair[0],
            "client_secret": pair[1],
            "code": code,
        }).encode(),
    );
    if resp.status != 200 {
        return "";
    }
    body = json_of(resp.text);
    return str(body.get("access_token") or "") if isinstance(body, dict) else "";
}

impl user_owns_installation(user_token: str, installation_id: int) -> dict[str, any] {
    nothing: dict[str, any] = {};
    if not user_token {
        return nothing;
    }
    result = gh_request(user_token, "GET", "/user/installations", {"per_page": 100});
    if not result["ok"] {
        return nothing;
    }
    data = result["data"];
    if not isinstance(data, dict) {
        return nothing;
    }
    rows = data.get("installations") or [];
    for row in rows {
        if not isinstance(row, dict) {
            continue;
        }
        if int(row.get("id") or 0) == installation_id {
            return row;
        }
    }
    return nothing;
}

impl sync_issue_state(holder: Root, t: Task, closed: bool, stamp: str) -> str {
    if t.gh_issue_number <= 0
        or not valid_full_name(t.gh_repo)
        or (t.gh_issue_state == "closed") == closed
    {
        return "";
    }
    if not repo_policy(holder, t.gh_repo, "auto_close")
        and not (closed and on_its_own(holder, t))
    {
        return "";
    }
    access = write_access(holder);
    if not access {
        return "";
    }
    c = access[0];
    where = t.gh_repo + " #" + str(t.gh_issue_number);
    want = "closed" if closed else "open";
    token = str(access[1]);
    result = close_issue(token, t.gh_repo, t.gh_issue_number)
        if closed
        else set_issue_state(token, t.gh_repo, t.gh_issue_number, want);
    if not result["ok"] {
        write_failed(c, result, "issue state write-back skipped for " + where);
        return "";
    }
    item = result["data"];
    updated = str(item.get("updated_at") or "") if isinstance(item, dict) else "";
    t.gh_issue_state = want;
    if updated > t.gh_updated_at {
        t.gh_updated_at = updated;
    }
    t.gh_synced_at = stamp;
    if result.get("already") {
        return where + " was already closed";
    }
    return ("closed " if closed else "reopened ") + where;
}

impl set_issue_state(
    token: str, full_name: str, number: int, want: str
) -> dict[str, any] {
    return gh_request(
        token,
        "PATCH",
        "/repos/" + full_name + "/issues/" + str(number),
        {},
        {"state": want},
    );
}

impl close_issue(token: str, full_name: str, number: int) -> dict[str, any] {
    seen = gh_request(token, "GET", "/repos/" + full_name + "/issues/" + str(number));
    item: any = seen.get("data");
    if seen.get("ok") and isinstance(item, dict) and item.get("state") == "closed" {
        return {**seen, "already": True};
    }
    return set_issue_state(token, full_name, number, "closed");
}

impl post_comment(
    token: str, full_name: str, number: int, body: str
) -> dict[str, any] {
    return gh_request(
        token,
        "POST",
        "/repos/" + full_name + "/issues/" + str(number) + "/comments",
        {},
        {"body": body},
    );
}

impl open_task_issue(
    holder: Root, t: Task, full_name: str, stamp: str
) -> dict[str, any] {
    if t.gh_issue_number != 0 {
        return {
            "ok": False,
            "error": "already_linked",
            "message": "This task already has a GitHub issue.",
        };
    }
    conns = [holder --> [?:GithubConnection]];
    c = conns[0] if conns else None;
    token = "";
    if isinstance(c, GithubConnection) and c.installation_id != 0 {
        token = installation_token(c.installation_id);
    }
    if not token {
        return {
            "ok": False,
            "error": "not_connected",
            "message": "Connect the GitHub App first.",
        };
    }
    body = (t.notes + "\n\n---\nTracked in Flowline.")
        if t.notes
        else "Tracked in Flowline.";
    result = gh_request(
        token,
        "POST",
        "/repos/" + full_name + "/issues",
        {},
        {"title": t.title, "body": body},
    );
    if not result["ok"] {
        if result.get("error") == "unauthorized" or result.get("error") == "not_found" {
            c.status = "invalid";
        }
        return result;
    }
    item = result["data"];
    if not isinstance(item, dict) {
        return {
            "ok": False,
            "error": "invalid",
            "message": "GitHub did not return the new issue.",
        };
    }
    t.gh_repo = full_name;
    t.gh_issue_number = int(item.get("number") or 0);
    t.gh_issue_state = str(item.get("state") or "open");
    t.gh_synced_at = stamp;
    t.issue_link = str(item.get("html_url") or "");
    t.updated_at = stamp;
    record_task_event(
        holder,
        t,
        "Opened GitHub issue " + full_name + " #" + str(t.gh_issue_number),
        stamp,
    );
    return {"ok": True};
}

impl open_new_task_issue(holder: Root, project: Project, t: Task, stamp: str) -> str {
    if t.gh_issue_number != 0 or t.issue_link.strip() or t.status == "Done" {
        return "";
    }
    names = [
        r.full_name
        for r in [project ->:HasRepo:->]
        if r.auto_issue and valid_full_name(r.full_name)
    ];
    if not names {
        return "";
    }
    names.sort();
    where = jid(holder);
    owner = "issue:" + lease_owner() + ":" + jid(t);
    held = False;
    why = "";
    try {
        held = acquire_sync_lease(where, owner, ISSUE_LEASE_SECONDS);
        if held or lease_holder(SYNC_LEASE + where) == MANUAL_OWNER {
            outcome = open_task_issue(holder, t, names[0], stamp);
            answered = int(outcome.get("status") or 0);
            if outcome["ok"] {
                why = "";
            } elif outcome.get("error") == "not_connected" {
                why = "GitHub is not connected.";
            } elif answered > 0 {
                why = "GitHub answered " + str(answered) + ".";
            } else {
                why = str(outcome.get("message") or "GitHub could not be reached.");
            }
            release_sync_lease(where, owner);
        } else {
            why = SYNC_BUSY;
        }
    } except Exception as e {
        why = "GitHub could not be reached.";
        log().warning("new task's issue for " + names[0] + " failed: " + str(e));
        if held {
            release_sync_lease(where, owner);
        }
    }
    if not why {
        return "";
    }
    log().warning("new task's issue not opened in " + names[0] + ": " + why);
    return "The task was made without its GitHub issue. "
        + why
        + " Open the task to create it.";
}

impl repo_policy(holder: Root, full_name: str, policy: str) -> bool {
    for r in [holder --> [?:Repo]] {
        if r.full_name == full_name {
            return bool(getattr(r, policy, False));
        }
    }
    return False;
}

impl write_access(holder: Root) -> list[any] {
    conns = [holder --> [?:GithubConnection]];
    c = conns[0] if conns else None;
    if not isinstance(c, GithubConnection)
        or c.installation_id == 0
        or c.status == "invalid"
    {
        return [];
    }
    token = installation_token(c.installation_id);
    return [c, token] if token else [];
}

impl write_failed(c: any, result: dict[str, any], what: str) {
    if result.get("error") == "unauthorized" and isinstance(c, GithubConnection) {
        c.status = "invalid";
    }
    log().warning(what + ": " + str(result.get("message") or result.get("error")));
}

impl held_label(held: list[str], name: str) -> str {
    for h in held {
        if h.lower() == name.lower() {
            return h;
        }
    }
    return "";
}

impl label_writes(
    holder: Root, t: Task, from_id: str, to_id: str, already: str
) -> list[list[str]] {
    if not from_id
        or from_id == to_id
        or t.gh_issue_number <= 0
        or not valid_full_name(t.gh_repo)
        or not repo_policy(holder, t.gh_repo, "label_sync")
    {
        return [];
    }
    ensure_arrows(holder);
    adding = "";
    on_pr = False;
    leaving: list[str] = [];
    for st in steps_of(holder) {
        for tr in st.transitions {
            named = tr.get("github_label", "");
            if jid(st) == from_id and tr["to"] == to_id {
                adding = named;
                on_pr = tr.get("carries", "") == "pr" and t.pr_number > 0;
            }
            if tr["to"] == from_id
                and named
                and tr.get("keep_label", "") != "yes"
                and named not in leaving
            {
                leaving.append(named);
            }
        }
    }
    writes: list[list[str]] = [];
    for gone in leaving {
        if gone.lower() == adding.lower() {
            continue;
        }
        on_its_pr = held_label(t.pr_labels, gone) if t.pr_number > 0 else "";
        if on_its_pr {
            writes.append([on_its_pr, "pr", "drop"]);
        }
        on_issue = held_label(t.gh_labels, gone);
        if on_issue {
            writes.append([on_issue, "issue", "drop"]);
        }
    }
    held = t.pr_labels if on_pr else t.gh_labels;
    if adding and adding.lower() != already.lower() and not held_label(held, adding) {
        writes.append([adding, "pr" if on_pr else "issue", "add"]);
    }
    return writes;
}

impl put_label(
    token: str, full_name: str, number: int, name: str, add: bool
) -> dict[str, any] {
    base = "/repos/" + full_name + "/issues/" + str(number) + "/labels";
    if add {
        return gh_request(token, "POST", base, {}, {"labels": [name]});
    }
    result = gh_request(token, "DELETE", base + "/" + quote(name, safe=""));
    return {"ok": True, "status": 404} if result.get("status") == 404 else result;
}

impl sync_step_labels(
    holder: Root, t: Task, from_id: str, to_id: str, already: str
) -> str {
    writes = label_writes(holder, t, from_id, to_id, already);
    if not writes {
        return "";
    }
    access = write_access(holder);
    if not access {
        return "";
    }
    notes: list[str] = [];
    for w in writes {
        number = t.pr_number if w[1] == "pr" else t.gh_issue_number;
        result = put_label(str(access[1]), t.gh_repo, number, w[0], w[2] == "add");
        if not result["ok"] {
            write_failed(access[0], result, "label write-back skipped for " + w[0]);
            continue;
        }
        if w[1] == "pr" {
            t.pr_labels = shift_label(t.pr_labels, w[0], w[2] == "add");
        } else {
            t.gh_labels = shift_label(t.gh_labels, w[0], w[2] == "add");
        }
        notes.append(
            ("labelled " if w[2] == "add" else "removed ") + w[0] + " on GitHub"
        );
    }
    return " · ".join(notes);
}

impl shift_label(held: list[str], name: str, on: bool) -> list[str] {
    kept = [h for h in held if h.lower() != name.lower()];
    return kept + [name] if on else kept;
}

impl ensure_repo_labels(holder: Root, full_name: str) -> int {
    access = write_access(holder);
    if not access or not valid_full_name(full_name) {
        return -1;
    }
    ensure_arrows(holder);
    steps = steps_of(holder);
    names: dict[str, str] = {};
    for st in steps {
        names[jid(st)] = st.name;
    }
    colours: dict[str, str] = {};
    for st in steps {
        colours[jid(st)] = LABEL_COLORS.get(st.color, "6A726E");
    }
    made = 0;
    seen: list[str] = [];
    for st in steps {
        for tr in st.transitions {
            named = tr.get("github_label", "");
            if not named or named.lower() in seen {
                continue;
            }
            seen.append(named.lower());
            result = gh_request(
                str(access[1]),
                "POST",
                "/repos/" + full_name + "/labels",
                {},
                {
                    "name": named,
                    "color": colours.get(tr["to"], "6A726E"),
                    "description": (
                        "Flowline: " + st.name + " → " + names.get(tr["to"], "")
                    )[:100],
                },
            );
            if result["ok"] {
                made = made + 1;
            } elif result.get("status") != 422 {
                write_failed(access[0], result, "label setup skipped for " + named);
            }
        }
    }
    return made;
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.github");
}

impl SameHost.redirect_request(
    req: Request, fp: any, code: int, msg: str, headers: any, newurl: str
) -> Request | None {
    if not self.follow or urlsplit(newurl).netloc != urlsplit(req.full_url).netloc {
        return None;
    }
    return super.redirect_request(req, fp, code, msg, headers, newurl);
}

impl http_call(
    method: str,
    url: str,
    headers: dict[str, str],
    body: bytes | None = None,
    seconds: float = 10.0,
    follow: bool = True,
) -> HttpReply {
    sent = dict(headers);
    sent["User-Agent"] = "Flowline";
    asked = Request(url, data=body, headers=sent, method=method);
    try {
        opener = build_opener(SameHost(follow=follow));
        with opener.open(asked, timeout=seconds) as got {
            return HttpReply(
                status=int(got.status),
                text=got.read().decode("utf-8", "replace"),
                remaining=str(got.headers.get("X-RateLimit-Remaining") or ""),
            );
        }
    } except HTTPError as e {
        text = "";
        try {
            text = e.read().decode("utf-8", "replace");
        } except Exception {}
        return HttpReply(
            status=int(e.code),
            text=text,
            remaining=str(e.headers.get("X-RateLimit-Remaining") or ""),
        );
    } except Exception {
        return HttpReply(status=0);
    }
}

impl json_of(text: str) -> any {
    try {
        return json.loads(text);
    } except ValueError {
        return None;
    }
}
