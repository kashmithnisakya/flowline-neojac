"""The flow line walkers: read a workspace's steps and their work, and seed the one flow
line."""

def flow_pool(holder: Root, project_id: str, done_days: int) -> list[Task];
def landing_step(t: Task, known: list[str], first_of_kind: dict[str, str]) -> str;

def transition(
    to: str,
    label: str,
    carries: str,
    trigger: str,
    github: str,
    keep: bool,
    verdict: str = "",
) -> dict[str, str];

def read_flow_line_meta(box: WorkflowSteps) -> dict[str, str];

walker:prot GetFlowLineMeta {
    has reports: list[dict[str, str]] = [];

    can start with Root entry;

    can read with WorkflowSteps entry;
}

glob STEP_TITLES: int = 2;
def read_flow_line(
    box: WorkflowSteps, holder: Root, project_id: str, with_counts: bool, done_days: int
) -> list[StepView];

walker:prot GetFlowLine {
    has project_id: str = "",
        with_counts: bool = True,
        done_days: int = 7,
        reports: list[list[StepView]] = [];

    can start with Root entry;

    can gather with WorkflowSteps entry;
}

walker:prot ListStepTasks {
    has step_id: str = "",
        project_id: str = "",
        done_days: int = 7,
        page: int = 1,
        page_size: int = 0,
        reports: list[TaskPage] = [];

    can start with Root entry;

    can gather with WorkflowStep entry;
}

walker:prot SeedWorkspace {
    has reports: list[list[StepView]] = [];

    can start with Root entry;

    can seed with WorkflowSteps entry;
}
