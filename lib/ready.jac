"""Ready for agents: what a workspace or a project still needs for a run, and the door
to its keys."""

import from "@jac/runtime" { navigate }

glob:pub AGENT_KEY_EVENT: str = "flowline:agent-key";

obj:pub ReadyItem {
    has key: str,
        label: str,
        done: bool,
        value: str = "",
        note: str = "",
        act: str = "";
}

def:pub readyItems(
    view: any, keys: AiKeys | None, runner: str, projectId: str = ""
) -> list[ReadyItem];
def:pub openAgentKey(provider: str);
def:pub openReady(key: str, view: any, runner: str);
