impl reply(status: int, said: dict[str, any], headers: dict[str, str] = {}) -> Response {
    return Response(
        status=status, ctype="application/json", headers=headers, body=json.dumps(said).encode()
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
            return "Header mismatch: MCP-Protocol-Version is not the request's protocol version";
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

impl discovered -> dict[str, any] {
    return {
        "supportedVersions": [MCP_VERSION],
        "capabilities": {"tools": {}},
        "_meta": {"io.modelcontextprotocol/serverInfo": server_info()},
        "instructions": INSTRUCTIONS,
        "ttlMs": 3600000,
        "cacheScope": "public",
    };
}

impl initialized(params: dict[str, any]) -> dict[str, any] {
    wanted = str(params.get("protocolVersion") or "");
    return {
        "protocolVersion": wanted if wanted in LEGACY_VERSIONS else LEGACY_VERSIONS[0],
        "capabilities": {"tools": {"listChanged": False}},
        "serverInfo": server_info(),
        "instructions": INSTRUCTIONS,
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

impl answer_call(
    holder: Root, id: any, params: dict[str, any], may_write: bool, modern: bool
) -> Response {
    refused = 400 if modern else 200;
    name = params.get("name");
    args = params.get("arguments");
    if args is None {
        args = {};
    }
    if not isinstance(name, str) or not name or not isinstance(args, dict) {
        return rpc_error(refused, id, -32602, "tools/call takes a tool's name and its arguments");
    }
    outcome = call_tool(holder, name, args, may_write);
    if outcome.get("unknown") {
        return rpc_error(refused, id, -32602, str(outcome.get("message") or ""));
    }
    return rpc_result(id, tool_result(outcome), modern);
}

impl dispatch(
    holder: Root, id: any, method: str, params: dict[str, any], may_write: bool, modern: bool
) -> Response {
    if method == "tools/list" {
        said: dict[str, any] = {"tools": listed_tools(may_write)};
        if modern {
            said["ttlMs"] = LIST_TTL_MS;
            said["cacheScope"] = "private";
        }
        return rpc_result(id, said, modern);
    }
    if method == "tools/call" {
        return answer_call(holder, id, params, may_write, modern);
    }
    if method == "ping" {
        return rpc_result(id, {}, modern);
    }
    if modern and method == "server/discover" {
        return rpc_result(id, discovered(), True);
    }
    if not modern and method == "initialize" {
        return rpc_result(id, initialized(params), False);
    }
    return rpc_error(
        404 if modern else 200,
        id,
        -32601,
        "Method not found: " + method[:64],
        {"supported": [MCP_VERSION] + LEGACY_VERSIONS} if method == "initialize" else {},
    );
}

impl mcp_post(asked: Request) -> Response {
    if len(asked.body) > MAX_BODY_BYTES {
        return rpc_error(413, None, -32600, "The request is too large");
    }
    if not origin_allowed(asked.headers.get("origin", ""), asked.headers.get("host", "")) {
        return rpc_error(403, None, -32600, "This origin may not call the MCP endpoint");
    }
    row = read_token(bearer_of(asked.headers.get("authorization", "")));
    holder = workspace_root(row.root_jid) if row is not None else None;
    if row is None or holder is None {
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
    held = consume_limit("mcp", jid(row), CALLS_PER_MINUTE, 60);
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
        return rpc_error(400, None, -32600, "Send one request at a time: a batch is not taken");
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
        return rpc_error(400, None, -32600, "A request's id is a string or a whole number");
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
    touch_token(row);
    return dispatch(holder, id, method, params, row.scope == "write", modern);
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
