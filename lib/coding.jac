"""The create dialog's rules for an agent that works in a repository: its steps, its coding agent and its model."""

glob REFUSED_AT: dict[str, str] = {
    "bad_name": "Role",
    "bad_role": "Role",
    "bad_event": "When",
    "no_sandbox": "Tools",
    "no_access": "Tools",
    "bad_tool": "Tools",
    "bad_mode": "Tools",
    "no_runner": "Runs on",
    "no_key": "Runs on",
    "bad_commands": "Runs on",
    "too_long": "Prompt",
    "bad_model": "Model",
};

def:pub codes(draft: dict[str, any]) -> bool;
def:pub dialogSteps(draft: dict[str, any]) -> list[str];
def:pub stepRefused(draft: dict[str, any], error: str) -> int;

def providerOf(runner: str) -> str;
def:pub keyFor(runner: str) -> str;
def:pub modelsFor(draft: dict[str, any], models: list[list[str]]) -> list[list[str]];
def:pub settleCoding(
    before: dict[str, any], draft: dict[str, any], defaultModel: str
) -> dict[str, any];
