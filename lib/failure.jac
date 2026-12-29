"""Why a load failed, read off what was raised: offline, no answer, a server error, a
refusal, or the page itself."""

import from "@jac/runtime" {
    RemoteDecodeError,
    RemoteFailed,
    RemoteRejected,
    RemoteTimeout,
    RemoteUnavailable,
}

glob FAILURE_TEXT: dict[str, str] = {
    "offline": "You are offline. This page will refresh when you are back.",
    "unreachable": "Flowline did not respond. Check your connection, or try again in a "
        "moment.",
    "server": "Flowline could not answer just now. Nothing was lost.",
    "refused": "This page hit a problem showing your data. Your work is safe.",
    "page": "This page hit a problem showing your data. Your work is safe.",
};

def:pub failureOf(e: any) -> str;
def:pub failureText(kind: str) -> str;
def:pub offersWayOut(kind: str) -> bool;
