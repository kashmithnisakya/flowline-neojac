"""The agent walkers: an AI teammate that plays one role, its setup and its drawn canvas."""

import from stdjac { encode }

def tool_kind(key: str) -> str;
def sandbox_ready -> bool;
def needs_sandbox(duties: list[str], tools: list[str]) -> bool;
def runner_problem(holder: Root, runner: str, model: str) -> dict[str, any];

def kept_ids(holder: Root, ids: list[str], steps: bool) -> list[str];
def commands_problem(raw: list[str]) -> dict[str, any];
def kept_commands(raw: list[str]) -> list[str];
def kept_repo(holder: Root, rid: str) -> str;
def setup_problem(holder: Root, f: dict[str, any]) -> dict[str, any];
def model_ready(holder: Root, model: str) -> bool;
def oldest_first(a: Agent) -> str;

walker:prot ListAgents {
    has reports: list[list[AgentView]] = [];

    can start with Root entry;

    can read with Agents entry;
}

walker:prot SaveAgent {
    has agent_id: str = "",
        name: str = "",
        role_id: str = "",
        projects: list[str] = [],
        steps: list[str] = [],
        event: str = "",
        tools: list[str] = [],
        access: dict[str, bool] = {},
        mode: str = "suggest",
        duties: list[str] = [],
        prompt: str = "",
        rules: str = "",
        model: str = "",
        runner: str = "",
        commands: list[str] = [],
        repo_id: str = "";

    can start with Root entry;

    can create with Agents entry;

    can update with Agent entry;

    def apply(holder: Root, a: Agent);
}

walker:prot SetAgentEnabled {
    has agent_id: str = "",
        enabled: bool = False;

    can start with Root entry;

    can flip with Agent entry;
}

def clean_canvas(raw: Canvas) -> Canvas;

walker:prot SaveAgentCanvas {
    has agent_id: str = "",
        canvas: Canvas = Canvas(nodes=[], edges=[]);

    can start with Root entry;

    can save with Agent entry;
}

walker:prot DeleteAgent {
    has agent_id: str = "";

    can start with Root entry;

    can remove with Agent entry;
}
