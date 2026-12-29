impl caller_of(token: str) -> Caller | None {
    row = read_token(token);
    if row is not None {
        holder = workspace_root(row.root_jid);
        if holder is None {
            return None;
        }
        return Caller(
            holder=holder, id=jid(row), may_write=row.scope == "write", access=row
        );
    }
    talk = read_run_token(token, "chat");
    if talk is not None {
        place = workspace_root(talk.root_jid);
        chat = open_chat(place, talk.run_jid) if place is not None else None;
        if chat is None or chat.cancel {
            return None;
        }
        return Caller(holder=place, id=jid(talk), may_write=True, chat=chat);
    }
    lent = read_run_token(token, "agent");
    holder = workspace_root(lent.root_jid) if lent is not None else None;
    run = open_run(holder, lent.run_jid)
        if lent is not None and holder is not None
        else None;
    if lent is None or holder is None or run is None or run.cancel or not run.task_id {
        return None;
    }
    return Caller(
        holder=holder,
        id=jid(lent),
        may_write=True,
        run_task=run.task_id,
        run_id=lent.run_jid,
    );
}

impl reply(
    status: int, said: dict[str, any], headers: dict[str, str] = {}
) -> Response {
    return Response(
        status=status,
        ctype="application/json",
        headers=headers,
        body=json.dumps(said).encode(),
    );
}

impl rpc_error(
    status: int, id: any, code: int, message: str, data: dict[str, any] = {}
) -> Response {
    error: dict[str, any] = {"code": code, "message": message};
    if data {
        error["data"] = data;
    }
    return reply(status, {"jsonrpc": "2.0", "id": id, "error": error});
}

impl rpc_result(id: any, result: dict[str, any], modern: bool) -> Response {
    said = dict(result);
    if modern {
        said["resultType"] = "complete";
    }
    return reply(200, {"jsonrpc": "2.0", "id": id, "result": said});
}

impl allowed_origins -> list[str] {
    raw = os.environ.get("FLOWLINE_MCP_ORIGINS") or "";
    return [o.strip().rstrip("/").lower() for o in raw.split(",") if o.strip()];
}

impl origin_allowed(origin: str, host: str) -> bool {
    said = origin.strip().rstrip("/").lower();
    if not said {
        return True;
    }
    if said in allowed_origins() {
        return True;
    }
    try {
        named = urlparse(said).netloc;
    } except Exception {
        return False;
    }
    return bool(named) and named == host.strip().lower();
}

impl bearer_of(header: str) -> str {
    parts = header.strip().split(" ", 1);
    if len(parts) == 2 and parts[0].lower() == "bearer" {
        return parts[1].strip();
    }
    return "";
}

impl header_name(raw: str) -> str {
    said = raw.strip();
    if said.startswith("=?base64?") and said.endswith("?=") {
        try {
            return base64.b64decode(said[9:-2]).decode();
        } except Exception {
            return "";
        }
    }
    return said;
}

impl headers_problem(asked: Request, method: str, params: dict[str, any]) -> str {
    said = asked.headers.get("mcp-method", "");
    if not said {
        return "Header mismatch: Mcp-Method is missing";
    }
    if said != method {
        return "Header mismatch: Mcp-Method is not the request's method";
    }
    if method == "tools/call" {
        named = header_name(asked.headers.get("mcp-name", ""));
        if not named {
            return "Header mismatch: Mcp-Name is missing";
        }
        if named != str(params.get("name") or "") {
            return "Header mismatch: Mcp-Name is not the tool's name";
        }
    }
    meta = params.get("_meta");
    if isinstance(meta, dict) {
        stated = meta.get("io.modelcontextprotocol/protocolVersion");
        if stated is not None and stated != MCP_VERSION {
            return "Header mismatch: MCP-Protocol-Version is not the request's "
                "protocol version";
        }
    }
    return "";
}

impl meta_problem(params: dict[str, any]) -> str {
    meta = params.get("_meta");
    if not isinstance(meta, dict) {
        return "The request has no _meta";
    }
    for key in ["protocolVersion", "clientCapabilities"] {
        if "io.modelcontextprotocol/" + key not in meta {
            return "The request's _meta has no io.modelcontextprotocol/" + key;
        }
    }
    return "";
}

impl server_info -> dict[str, str] {
    return {"name": SERVER_NAME, "title": SERVER_TITLE, "version": SERVER_VERSION};
}

impl instructions(run_task: str) -> str {
    if not run_task {
        return INSTRUCTIONS;
    }
    return "Flowline is the task tracker this run's task comes from. The task's id is "
        + run_task
        + ": get_task reads it, with its notes and its checklist, as it is now. The "
            "other tools "
        + "that read cover this task's project only. The tools that write take this "
            "task's id "
        + "only, and none of them moves it to another step itself: finish_step gives "
            "the run's "
        + "verdict, which moves it once the run ends on a project that runs on its "
            "own. Tick a "
        + "checklist item only once its work is done.";
}

impl discovered(run_task: str) -> dict[str, any] {
    return {
        "supportedVersions": [MCP_VERSION],
        "capabilities": {"tools": {}},
        "_meta": {"io.modelcontextprotocol/serverInfo": server_info()},
        "instructions": instructions(run_task),
        "ttlMs": 3600000,
        "cacheScope": "private" if run_task else "public",
    };
}

impl initialized(params: dict[str, any], run_task: str) -> dict[str, any] {
    wanted = str(params.get("protocolVersion") or "");
    return {
        "protocolVersion": wanted if wanted in LEGACY_VERSIONS else LEGACY_VERSIONS[0],
        "capabilities": {"tools": {"listChanged": False}},
        "serverInfo": server_info(),
        "instructions": instructions(run_task),
    };
}

impl tool_result(outcome: dict[str, any]) -> dict[str, any] {
    if outcome.get("ok") {
        data: dict[str, any] = outcome.get("data") or {};
        return {
            "content": [{"type": "text", "text": json.dumps(data)}],
            "structuredContent": data,
            "isError": False,
        };
    }
    return {
        "content": [{"type": "text", "text": str(outcome.get("message") or "")}],
        "isError": True,
    };
}

impl tools_for(who: Caller) -> list[dict[str, any]] {
    offered = listed_tools(who.may_write, who.run_task);
    if who.chat is None {
        return offered;
    }
    shown: list[dict[str, any]] = [];
    for t in offered {
        if t["name"] == "update_task" {
            schema: dict[str, any] = dict(t["inputSchema"]);
            fields: dict[str, any] = schema["properties"];
            schema["properties"] = {k: fields[k] for k in CHAT_FIELDS};
            t["inputSchema"] = schema;
            t["description"] = "Set a task's due date or its pull request link, which "
                "a step may need before it takes the task.";
        }
        if t["annotations"]["readOnlyHint"] or t["name"] in CHAT_WRITES {
            shown.append(t);
        }
    }
    return shown;
}

impl chat_refusal(chat: ChatSession, name: str, args: dict[str, any]) -> str {
    if not find_tool(name).get("write") {
        return "";
    }
    if name not in CHAT_WRITES {
        return "The chat may create a task and move one. It may not use " + name + ".";
    }
    if name == "update_task" and [k for k in args if k not in CHAT_FIELDS] {
        return "The chat may set a task's due date and pull request link only.";
    }
    asked = len(chat.asks);
    if chat.answered >= asked or chat.halt >= asked {
        return "The chat may change tasks only while it answers a message.";
    }
    return "";
}

impl answer_call(
    who: Caller, id: any, params: dict[str, any], modern: bool
) -> Response {
    refused = 400 if modern else 200;
    name = params.get("name");
    args = params.get("arguments");
    if args is None {
        args = {};
    }
    if not isinstance(name, str) or not name or not isinstance(args, dict) {
        return rpc_error(
            refused, id, -32602, "tools/call takes a tool's name and its arguments"
        );
    }
    held = chat_refusal(who.chat, name, args) if who.chat is not None else "";
    if held {
        return rpc_result(id, tool_result({"ok": False, "message": held}), modern);
    }
    outcome = call_tool(
        who.holder, name, args, who.may_write, who.run_task, who.run_id
    );
    if outcome.get("unknown") {
        return rpc_error(refused, id, -32602, str(outcome.get("message") or ""));
    }
    return rpc_result(id, tool_result(outcome), modern);
}

impl dispatch(
    who: Caller, id: any, method: str, params: dict[str, any], modern: bool
) -> Response {
    if method == "tools/list" {
        said: dict[str, any] = {"tools": tools_for(who)};
        if modern {
            said["ttlMs"] = LIST_TTL_MS;
            said["cacheScope"] = "private";
        }
        return rpc_result(id, said, modern);
    }
    if method == "tools/call" {
        return answer_call(who, id, params, modern);
    }
    if method == "ping" {
        return rpc_result(id, {}, modern);
    }
    if modern and method == "server/discover" {
        return rpc_result(id, discovered(who.run_task), True);
    }
    if not modern and method == "initialize" {
        return rpc_result(id, initialized(params, who.run_task), False);
    }
    return rpc_error(
        404 if modern else 200,
        id,
        -32601,
        "Method not found: " + method[:64],
        {"supported": [MCP_VERSION] + LEGACY_VERSIONS}
            if method == "initialize"
            else {},
    );
}

impl mcp_post(asked: Request) -> Response {
    if len(asked.body) > MAX_BODY_BYTES {
        return rpc_error(413, None, -32600, "The request is too large");
    }
    if not origin_allowed(
        asked.headers.get("origin", ""), asked.headers.get("host", "")
    ) {
        return rpc_error(
            403, None, -32600, "This origin may not call the MCP endpoint"
        );
    }
    who = caller_of(bearer_of(asked.headers.get("authorization", "")));
    if who is None {
        return reply(
            401,
            {
                "jsonrpc": "2.0",
                "id": None,
                "error": {
                    "code": -32001,
                    "message": "Send a Flowline access token as a bearer token",
                },
            },
            {"WWW-Authenticate": "Bearer realm=\"flowline\""},
        );
    }
    held = consume_limit("mcp", who.id, CALLS_PER_MINUTE, 60);
    if held > 0 {
        return reply(
            429,
            {
                "jsonrpc": "2.0",
                "id": None,
                "error": {
                    "code": -32002,
                    "message": "Too many calls: try again in " + str(held) + " seconds",
                },
            },
            {"Retry-After": str(held)},
        );
    }
    version = asked.headers.get("mcp-protocol-version", "").strip();
    if version and version != MCP_VERSION and version not in LEGACY_VERSIONS {
        return rpc_error(
            400,
            None,
            -32022,
            "Unsupported protocol version",
            {"supported": [MCP_VERSION] + LEGACY_VERSIONS, "requested": version[:32]},
        );
    }
    modern = version == MCP_VERSION;
    message: any = None;
    try {
        message = json.loads(asked.body.decode());
    } except Exception {
        return rpc_error(400, None, -32700, "The request is not JSON");
    }
    if isinstance(message, list) {
        return rpc_error(
            400, None, -32600, "Send one request at a time: a batch is not taken"
        );
    }
    if not isinstance(message, dict)
        or message.get("jsonrpc") != "2.0"
        or not isinstance(message.get("method"), str)
    {
        return rpc_error(400, None, -32600, "Not a JSON-RPC 2.0 request");
    }
    method = str(message["method"]);
    if "id" not in message {
        return Response(status=202, ctype="application/json");
    }
    id = message["id"];
    if not (isinstance(id, str) or isinstance(id, int)) or isinstance(id, bool) {
        return rpc_error(
            400, None, -32600, "A request's id is a string or a whole number"
        );
    }
    params = message.get("params");
    if params is None {
        params = {};
    }
    if not isinstance(params, dict) {
        return rpc_error(400 if modern else 200, id, -32602, "params is an object");
    }
    if modern {
        problem = headers_problem(asked, method, params);
        if problem {
            return rpc_error(400, id, -32020, problem);
        }
        if method == "tools/list" or method == "tools/call" {
            problem = meta_problem(params);
            if problem {
                return rpc_error(400, id, -32602, problem);
            }
        }
    }
    if who.access is not None {
        touch_token(who.access);
    }
    return dispatch(who, id, method, params, modern);
}

impl not_allowed -> Response {
    return reply(
        405,
        {
            "jsonrpc": "2.0",
            "id": None,
            "error": {"code": -32600, "message": "The MCP endpoint takes POST"},
        },
        {"Allow": "POST"},
    );
}

impl mcp_get(asked: Request) -> Response {
    return not_allowed();
}

impl mcp_delete(asked: Request) -> Response {
    return not_allowed();
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.mcp");
}
