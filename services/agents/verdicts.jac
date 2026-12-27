"""A run's verdict: the words its step offers, the one it gave through finish_step, and the move it makes."""

glob HOLD: str = "hold",
     SUMMARY: str = "summary",
     NOTE_MAX: int = 8000,
     HIDDEN: str = "[hidden]",
     ENDED: str = "This run is not running, so it gives no verdict now.",
     NOT_ON_ITS_OWN: str = "Kept. This project does not run on its own, so the task stays where it "
         "is.";

def ensure_verdicts(holder: Root);
def add_links(steps: list[WorkflowStep]);
def template_verdicts -> dict[str, str];
def step_verdicts(holder: Root, step_id: str) -> list[list[any]];
def offered_verdicts(holder: Root, step_id: str) -> list[str];
def reviews_here(holder: Root, step_id: str) -> bool;
def give_verdict(holder: Root, run_id: str, verdict: str, note: str) -> dict[str, any];
def finish_words(holder: Root, run: AgentRun, edit: bool) -> str;
def before_words(holder: Root, run: AgentRun) -> str;
def follow_verdict(holder: Root, run: AgentRun, t: Task, what: str, now: str) -> bool;
