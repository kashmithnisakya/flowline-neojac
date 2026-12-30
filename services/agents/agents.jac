"""Whether the workspace's agents have started, and their runs: a task's, the page's, a
retry and a cancel."""

import from stdjac { encode }

glob ATTENTION_DAYS: int = 14,
     RUNS_PAGE: int = 30,
     RUNS_PAGE_MAX: int = 300;

def refusal(error: str, message: str) -> dict[str, any];

def read_ai(holder: Root) -> AiSettings;
def came_on(holder: Root) -> list[str];

walker:prot GetAiSettings {
    has reports: list[AiSettings] = [];

    can start with Root entry;
}

walker:prot PauseAgents {
    has paused: bool = True,
        reports: list[AiSettings] = [];

    can start with Root entry;

    can hold with AgentRuns entry;
}

walker:prot SeenAlwaysOn {
    can start with Root entry;

    can note with AgentRuns entry;
}

walker:prot ListRuns {
    has task_id: str = "",
        reports: list[list[AgentRunView]] = [];

    can start with Root entry;

    can gather with AgentRuns entry;
}

def attention_runs(box: AgentRuns) -> list[AgentRun];

walker:prot ListAgentRuns {
    has attention: bool = False,
        page: int = 1,
        page_size: int = RUNS_PAGE,
        reports: list[AgentRunPage] = [];

    can start with Root entry;

    can gather with AgentRuns entry;
}

walker find_run {
    has run_id: str = "";

    can locate with Root entry;
}

def settle_run_task(holder: Root, run: AgentRun, stamp: str);

walker:prot RetryRun(find_run) {
    can retry with AgentRun entry;
}

walker:prot CancelRun(find_run) {
    can cancel with AgentRun entry;
}

def with_answer(asked: RunAsk, option: str) -> RunAsk;

walker:prot AnswerPermission(find_run) {
    has ref: str = "",
        option: str = "";

    can answer with AgentRun entry;
}
