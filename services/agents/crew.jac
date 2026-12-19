"""The agent walkers: one agent for each role, made by Flowline, its few editable settings and its canvas."""

import from stdjac { encode }

def tool_kind(key: str) -> str;
def sandbox_ready -> bool;
def runner_problem(holder: Root, runner: str, model: str) -> dict[str, any];

def commands_problem(raw: list[str]) -> dict[str, any];
def kept_commands(raw: list[str]) -> list[str];
def kept_repo(holder: Root, rid: str) -> str;
def edit_problem(f: dict[str, any]) -> dict[str, any];
def model_ready(holder: Root, model: str) -> bool;

def role_agents(holder: Root, roles: list[Role], steps: list[WorkflowStep]) -> list[Agent];
def ensure_role_agents(holder: Root) -> list[Agent];
def run_counts(holder: Root, today: str, monday: str) -> dict[str, dict[str, int]];
def listed(agents: list[Agent], holder: Root, today: str, monday: str) -> list[AgentView];

walker:prot ListAgents {
    has today: str = "",
        monday: str = "",
        reports: list[list[AgentView]] = [];

    can start with Root entry;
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
