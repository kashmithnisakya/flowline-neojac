impl failureOf(e: any) -> str {
    if isinstance(e, RemoteUnavailable) {
        w: any = window;
        return "unreachable" if w.navigator.onLine else "offline";
    }
    if isinstance(e, RemoteRejected) {
        return "refused";
    }
    if isinstance(e, RemoteFailed) or isinstance(e, RemoteTimeout) {
        return "server";
    }
    if isinstance(e, RemoteDecodeError) and "not JSON" in str(e.detail) {
        return "server";
    }
    return "page";
}

impl failureText(kind: str) -> str {
    return FAILURE_TEXT[kind] if kind in FAILURE_TEXT else FAILURE_TEXT["server"];
}

impl offersWayOut(kind: str) -> bool {
    return kind == "page" or kind == "refused";
}
