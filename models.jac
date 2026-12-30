"""Every node, edge and obj the app persists or reports, and the readers of the data
graph."""

import from stdjac { jobj }

def resolve(anchor_id: str) -> any;
def on_attached(holder: any, fresh: any);
def valid_full_name(full_name: str) -> bool;
def is_container(owner: Node) -> bool;
def owned(holder: Node, target: Node) -> bool;
def home_of(target: Node) -> Root;

obj CheckItem {
    has id: str,
        text: str,
        done: bool = False;
}

obj AskOption {
    has id: str,
        name: str = "",
        kind: str = "";
}

obj RunAsk {
    has ref: str = "",
        tool: str = "",
        title: str = "",
        body: str = "",
        options: list[AskOption] = [],
        answer: str = "",
        asked_at: str = "";
}

obj RunLimits {
    has seconds: int = 0,
        steps: int = 0,
        cost_cents: int = 0;
}

obj ChatAsk {
    has n: int,
        text: str,
        at: str = "",
        after: int = 0,
        end: str = "";
}

obj RunResult {
    has stop: str = "",
        changed: bool = False,
        push: str = "",
        branch: str = "",
        base: str = "",
        head_sha: str = "",
        files: int = 0,
        summary: str = "",
        error: str = "";
}

obj RunPost {
    has comment: bool = False,
        review: bool = False,
        head: str = "",
        moved_from: str = "",
        moved_to: str = "",
        close: bool = False,
        merge: bool = False,
        merge_onto: str = "",
        checks_since: str = "",
        after: str = "",
        tries: int = 0,
        said: list[str] = [];
}

node Organization {
    has name: str = "",
        guide_hidden: bool = False,
        guide_seen: list[str] = [];
}

obj OrganizationView {
    has name: str = "";
}

node Project {
    has name: str,
        description: str = "",
        active: bool = True,
        created_at: str = "",
        main_repo: str = "",
        on_its_own: bool = False,
        task_total: int = 0,
        done_total: int = 0,
        seeded_done_total: int = 0,
        tallies_at: str = "",
        week_added: dict[str, int] = {},
        week_finished: dict[str, int] = {},
        history_at: str = "",
        keys_at: str = "";
}

node Repo {
    has full_name: str,
        auto_sync: bool = False,
        issue_cursor: str = "",
        auto_done: bool = False,
        auto_close: bool = False,
        label_sync: bool = False,
        auto_issue: bool = False;
}

node Task {
    has title: str,
        category: str,
        priority: str,
        step_id: str = "",
        status: str = "Backlog",
        due_date: str = "",
        notes: str = "",
        issue_link: str = "",
        pr_link: str = "",
        review_due: str = "",
        created_at: str = "",
        updated_at: str = "",
        sort_order: float = 0.0,
        tags: list[str] = [],
        estimate: float = 0.0,
        gh_repo: str = "",
        gh_issue_number: int = 0,
        gh_issue_state: str = "",
        gh_synced_at: str = "",
        gh_updated_at: str = "",
        pr_updated_at: str = "",
        gh_parent_repo: str = "",
        gh_parent_number: int = 0,
        gh_sub_total: int = 0,
        gh_sub_done: int = 0,
        pr_number: int = 0,
        pr_state: str = "",
        gh_assignees: list[str] = [],
        gh_labels: list[str] = [],
        pr_labels: list[str] = [],
        pr_review_state: str = "",
        pr_review_at: str = "",
        done_at: str = "",
        checklist: list[CheckItem] = [],
        start_date: str = "",
        ai_state: str = "",
        ai_queued_at: str = "",
        project_id: str = "",
        row_key: str = "",
        title_key: str = "",
        category_key: str = "",
        priority_rank: int = 1,
        due_key: str = "";
    def keep_keys;
    def set_status(status: str, stamp: str);
    def to_view -> TaskView;
    def row_with(project_id: str, project_name: str) -> TaskRow;
    def view_with(project_id: str, project_name: str) -> TaskView;
}

glob NOTE_LEAD_MAX: int = 200;

def note_lead(notes: str) -> str;
def checklist_counts(items: list[CheckItem]) -> list[int];

node LogDay {
    has date: str,
        entry_total: int = -1,
        tallied: bool = False;
}

node LogEntry {
    has date: str,
        activity: str,
        at: str = "",
        task_id: str = "",
        task_title: str = "",
        category: str = "",
        repo: str = "",
        issue_link: str = "",
        pr_link: str = "",
        status: str = "",
        notes: str = "",
        tags: str = "",
        project_name: str = "",
        sort_key: str = "",
        item_count: int = 0;
}

node GithubConnection {
    has installation_id: int = 0,
        account_login: str = "",
        account_avatar: str = "",
        status: str = "ok",
        connected_at: str = "",
        last_sync_at: str = "",
        pending_state: str = "",
        pending_at: str = "",
        contents: str = "";
}

node Role {
    has name: str,
        blurb: str = "",
        color: str = "",
        sort_order: float = 0.0;
}

node Agents {}

node Agent {
    has name: str,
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
        enabled: bool = False,
        runner: str = "",
        commands: list[str] = [],
        repo_id: str = "",
        for_role: bool = False,
        created_at: str = "",
        updated_at: str = "";
}

node AiProviders {
    has default_model: str = "",
        daily_tokens: int = 500000,
        day_tokens: dict[str, int] = {};
}

node AiProvider {
    has key: str,
        secret: str = "",
        key_last: str = "",
        base_url: str = "",
        custom_model: str = "",
        tested_at: str = "",
        refused_at: str = "",
        for_agents: bool = False,
        updated_at: str = "";

    def holds_key -> bool;
}

node AgentRun {
    has task_id: str,
        responsibility_id: str,
        key: str,
        run_key: str,
        step_id: str = "",
        status: str = "queued",
        pr_repo: str = "",
        pr_number: int = 0,
        head_sha: str = "",
        verdict: str = "",
        verdict_note: str = "",
        comments: int = 0,
        blocking: int = 0,
        summary: str = "",
        review_url: str = "",
        error: str = "",
        model: str = "",
        tokens_in: int = 0,
        tokens_out: int = 0,
        cost_usd: float = 0.0,
        attempts: int = 0,
        tries_from: int = 0,
        lease_until: str = "",
        next_try_at: str = "",
        job_id: str = "",
        queued_at: str = "",
        started_at: str = "",
        finished_at: str = "",
        kind: str = "",
        agent: str = "",
        session_id: str = "",
        branch: str = "",
        base: str = "",
        ask: RunAsk = RunAsk(),
        ask_until: str = "",
        waited: int = 0,
        may_edit: bool = False,
        follow_up: int = 0,
        seq: int = 0,
        cancel: bool = False,
        result: RunResult = RunResult(),
        steps: int = 0,
        limits: RunLimits = RunLimits(),
        limit_passed: str = "",
        limit_passed_at: str = "",
        posting: str = "",
        post: RunPost = RunPost();
}

node RunEvent {
    has seq: int,
        first_seq: int,
        attempt: int = 1,
        kind: str = "",
        ref: str = "",
        tool: str = "",
        status: str = "",
        title: str = "",
        path: str = "",
        body: str = "",
        at: str = "";
}

node ChatSession {
    has title: str = "",
        project_id: str = "",
        repo: str = "",
        status: str = "idle",
        ready: bool = False,
        asks: list[ChatAsk] = [],
        taken: int = 0,
        answered: int = 0,
        halt: int = 0,
        seq: int = 0,
        attempts: int = 0,
        lease_until: str = "",
        created_at: str = "",
        last_at: str = "",
        started_at: str = "",
        agent: str = "",
        model: str = "",
        tokens_in: int = 0,
        tokens_out: int = 0,
        cost_usd: float = 0.0,
        cancel: bool = False,
        result: RunResult = RunResult();
}

node WorkflowStep {
    has name: str,
        kind: str = "active",
        color: str = "",
        owner: str = "",
        blurb: str = "",
        x: float = 0.0,
        y: float = 0.0,
        sort_order: float = 0.0,
        transitions: list[dict[str, str]] = [],
        needs_due_date: bool = False,
        needs_pr: bool = False,
        created_at: str = "",
        updated_at: str = "";
    def refusal(due_date: str, pr_link: str) -> str;
}

node Projects {
    has categories: list[str] = [];
}

node Roles {}

node WorkflowSteps {
    has name: str = "Flow line",
        template_key: str = "",
        arrows_at: str = "",
        verdicts_at: str = "",
        links_at: str = "";
}

node Logs {}

node AgentRuns {
    has enabled: bool = False,
        enabled_at: str = "",
        told_always_on: bool = False,
        day_counts: dict[str, int] = {},
        paused: bool = False,
        paused_at: str = "";
}

node FilterSets {
    has board: dict[str, str] = {},
        board_set: str = "",
        board_at: str = "";
}

node FilterSet {
    has name: str,
        page: str = "board",
        filters: dict[str, str] = {},
        created_at: str = "",
        updated_at: str = "";
}

edge HasRepo: Project --> Repo {}

obj TaskRow {
    has id: str,
        title: str,
        category: str,
        priority: str,
        status: str,
        due_date: str,
        created_at: str,
        updated_at: str,
        sort_order: float,
        issue_link: str,
        pr_link: str,
        review_due: str,
        project_id: str,
        project_name: str,
        step_id: str = "",
        tags: list[str] = [],
        estimate: float = 0.0,
        gh_repo: str = "",
        gh_issue_number: int = 0,
        gh_issue_state: str = "",
        gh_parent_repo: str = "",
        gh_parent_number: int = 0,
        gh_sub_total: int = 0,
        gh_sub_done: int = 0,
        pr_number: int = 0,
        pr_state: str = "",
        start_date: str = "",
        done_at: str = "",
        note_lead: str = "",
        checklist_done: int = 0,
        checklist_total: int = 0,
        ai_state: str = "";
}

obj TaskView(TaskRow) {
    has notes: str = "",
        gh_synced_at: str = "",
        gh_assignees: list[str] = [],
        pr_review_state: str = "",
        checklist: list[CheckItem] = [],
        refused: str = "",
        issue_note: str = "";
}

obj WeeklyHistory {
    has weeks: list[str] = [],
        added: list[int] = [],
        finished: list[int] = [],
        scope: list[int] = [],
        done: list[int] = [];
}

obj TaskPage {
    has rows: list[TaskRow] = [],
        page: int = 1,
        page_size: int = 50,
        has_more: bool = False,
        total: int = 0,
        older: int = 0,
        scope_total: int = 0;
}

obj LogPage {
    has rows: list[LogEntry] = [],
        page: int = 1,
        page_size: int = 200,
        has_more: bool = False,
        total: int = 0;
}

obj ProjectTally {
    has project_id: str,
        total: int = 0,
        done: int = 0,
        blocked: int = 0,
        active: int = 0;
}

obj TaskTotals {
    has open: int = 0,
        overdue: int = 0,
        blocked: int = 0,
        done_by_week: list[int] = [],
        done_by_day: list[int] = [],
        projects: list[ProjectTally] = [],
        categories: list[str] = [];
}

obj LogTotals {
    has by_week: list[int] = [],
        by_day: list[int] = [];
}

obj RepoView {
    has id: str,
        full_name: str,
        project_id: str,
        project_name: str,
        auto_sync: bool = False,
        auto_done: bool = False,
        auto_close: bool = False,
        label_sync: bool = False,
        auto_issue: bool = False;
}

obj RoleView {
    has id: str,
        name: str,
        blurb: str,
        color: str,
        sort_order: float,
        agent_id: str = "",
        agent_on: bool = False;
}

obj FilterSetView {
    has id: str,
        name: str,
        page: str,
        filters: dict[str, str];
}

def filter_set_view(s: FilterSet) -> FilterSetView;

obj AgentRunView {
    has id: str,
        task_id: str,
        responsibility_id: str,
        key: str,
        status: str,
        pr_repo: str,
        pr_number: int,
        head_sha: str,
        verdict: str,
        comments: int,
        blocking: int,
        summary: str,
        review_url: str,
        error: str,
        model: str,
        tokens_in: int,
        tokens_out: int,
        cost_usd: float,
        attempts: int,
        next_try_at: str,
        queued_at: str,
        started_at: str,
        finished_at: str,
        kind: str = "",
        agent: str = "",
        branch: str = "",
        seq: int = 0,
        cancel: bool = False,
        ask: RunAsk = RunAsk(),
        ask_until: str = "",
        may_edit: bool = False,
        follow_up: int = 0,
        pushed: bool = False,
        steps: int = 0,
        limits: RunLimits = RunLimits(),
        waited: int = 0,
        verdict_note: str = "";
}

obj RunEventView {
    has seq: int,
        first_seq: int,
        attempt: int,
        kind: str,
        ref: str,
        tool: str,
        status: str,
        title: str,
        path: str,
        body: str,
        at: str;
}

obj RunEventPage {
    has rows: list[RunEventView],
        last_seq: int = 0,
        has_more: bool = False;
}

obj ChatLine {
    has id: str,
        title: str,
        project_id: str,
        repo: str,
        status: str,
        created_at: str,
        last_at: str;
}

obj ChatView(ChatLine) {
    has asks: list[ChatAsk] = [],
        answered: int = 0,
        ready: bool = False,
        seq: int = 0,
        agent: str = "",
        model: str = "";
}

obj ChatPage {
    has chat: ChatView,
        rows: list[RunEventView],
        last_seq: int = 0,
        has_more: bool = False;
}

obj AgentRunLine(AgentRunView) {
    has task_title: str = "",
        project_name: str = "";
}

obj AgentRunPage {
    has rows: list[AgentRunLine],
        has_more: bool = False,
        runs_today: int = 0,
        daily_limit: int = 0;
}

obj AiSettings {
    has enabled: bool,
        enabled_at: str,
        came_on: list[str] = [],
        runner: str = "",
        paused: bool = False;
}

obj AgentView {
    has id: str,
        name: str,
        role_id: str,
        projects: list[str],
        steps: list[str],
        event: str,
        tools: list[str],
        access: dict[str, bool],
        mode: str,
        duties: list[str],
        prompt: str,
        starting: str,
        model: str,
        runs: bool,
        updated_at: str,
        runner: str = "",
        commands: list[str] = [],
        repo_id: str = "",
        for_role: bool = False,
        today: int = 0,
        working: int = 0,
        week_runs: int = 0,
        week_done: int = 0,
        week_cancelled: int = 0,
        week_tokens: int = 0;
}

obj AccessTokenView {
    has id: str,
        name: str,
        scope: str,
        last_four: str,
        created_at: str,
        last_used_at: str = "";
}

obj ProviderView {
    has key: str,
        name: str,
        connected: bool,
        key_last: str,
        tested_at: str,
        refused_at: str = "",
        roles: int = 0;
}

obj AiKeys {
    has providers: list[ProviderView],
        models: list[list[str]],
        default_model: str,
        daily_tokens: int,
        tokens_today: int,
        secrets_ready: bool,
        sandbox_ready: bool = False;
}

def agent_implements(a: Agent) -> bool;

def agent_run_view(r: AgentRun) -> AgentRunView;
def run_event_view(e: RunEvent) -> RunEventView;
def chat_line(c: ChatSession) -> ChatLine;
def chat_view(c: ChatSession) -> ChatView;

def role_view(r: Role) -> RoleView;

obj StepView {
    has id: str,
        name: str,
        kind: str,
        color: str,
        x: float,
        y: float,
        sort_order: float,
        owner: str = "",
        blurb: str = "",
        needs_due_date: bool = False,
        needs_pr: bool = False,
        prev_ids: list[str] = [],
        next_ids: list[str] = [],
        next_labels: list[str] = [],
        next_carries: list[str] = [],
        next_triggers: list[str] = [],
        next_github_labels: list[str] = [],
        next_keep_labels: list[bool] = [],
        task_count: int = 0,
        task_titles: list[str] = [],
        ai: list[str] = [];
}

obj GithubConnectionView {
    has connected: bool = False,
        account_login: str = "",
        account_avatar: str = "",
        status: str = "",
        connected_at: str = "",
        last_sync_at: str = "",
        webhook_seen_at: str = "",
        configured: bool = False,
        missing_config: list[str] = [],
        contents: str = "",
        sandbox_ready: bool = False;
}

obj GhRepoRow {
    has full_name: str,
        private: bool = False,
        description: str = "",
        attached: bool = False,
        open_issues: int = 0;
}

obj GhIssueRow {
    has number: int,
        title: str,
        state: str,
        labels: list[str] = [],
        html_url: str = "",
        already_imported: bool = False,
        imported_task_id: str = "";
}

obj GhPrRow {
    has number: int,
        title: str,
        state: str,
        author: str = "",
        html_url: str = "",
        linked_task_id: str = "",
        updated_at: str = "";
}

def repo_view(r: Repo) -> RepoView;

def projects_of(holder: Root) -> list[Project];
def repo_of_project(p: Project) -> str;
def default_project(holder: Root) -> Project | None;
def on_its_own(holder: Root, t: Task) -> bool;

def roles_of(holder: Root) -> list[Role];

def filter_sets_of(holder: Root) -> list[FilterSet];
def page_filter_sets(holder: Root, which: str) -> list[FilterSet];

def steps_of(holder: Root) -> list[WorkflowStep];
def agents_on_step(holder: Root, step: WorkflowStep, project_id: str) -> list[Agent];
def runs_of_task(holder: Root, tid: str) -> list[AgentRun];
def run_by_key(holder: Root, said: str) -> list[AgentRun];
def active_run(holder: Root, tid: str, rid: str) -> list[AgentRun];
def events_of(run: AgentRun | ChatSession, after: int) -> list[RunEvent];
def chats_of(box: AgentRuns) -> list[ChatSession];
def settle_ai(holder: Root, t: Task, now: dict[str, str], stamp: str);
def open_run_count(holder: Root) -> int;
def agents_started(holder: Root) -> bool;

def agent_run_key(task_id: str, responsibility_id: str, head_sha: str) -> str;
def days_between(holder: Root, since: str, until: str) -> list[LogDay];
def day_entries(day: LogDay, start: int, stop: int) -> list[LogEntry];
def day_task_entries(day: LogDay, tid: str) -> list[LogEntry];
def day_import_lines(day: LogDay, full_name: str) -> list[LogEntry];
def task_entries_between(
    holder: Root, tid: str, since: str, until: str
) -> list[LogEntry];
def blocked_lines(holder: Root, tid: str, since: str, until: str) -> list[LogEntry];
def entry_key(at: str, date: str, id: str) -> str;
def tally_entry(day: LogDay, row: LogEntry, delta: int);
def note_entry(day: LogDay, row: LogEntry);
def forget_entry(row: LogEntry);
def all_tasks(holder: Root) -> list[Task];

def all_tasks_in(holder: Root, said: str) -> list[Task];
def open_tasks(holder: Root) -> list[Task];
def done_since(holder: Root, since: str) -> list[Task];
def done_before(holder: Root, cutoff: str) -> list[Task];

def done_before_in(holder: Root, cutoff: str, said: str) -> list[Task];

def done_tasks(holder: Root) -> list[Task];

def done_tasks_in(holder: Root, said: str) -> list[Task];
def working_tasks(holder: Root, cutoff: str) -> list[Task];
def project_tasks_in(p: Project, said: str) -> list[Task];

def project_open(p: Project) -> list[Task];

def project_done(p: Project) -> list[Task];

def project_done_in(p: Project, said: str) -> list[Task];

def project_done_since(p: Project, since: str) -> list[Task];

def project_done_before(p: Project, cutoff: str) -> list[Task];
def done_since_count(holder: Root, since: str) -> int;

def project_done_since_count(p: Project, since: str) -> int;

def project_done_before_in(p: Project, cutoff: str, said: str) -> list[Task];

def project_working(p: Project, cutoff: str) -> list[Task];
def tasks_on_step(holder: Root, step: str) -> list[Task];
def done_in_window(holder: Root, lo: str, hi: str) -> list[Task];

glob LOOKUP_ONE_BY_ONE: int = 8;

def number_range(numbers: list[int]) -> list[int];

def tasks_by_issue(holder: Root, full_name: str, numbers: list[int]) -> list[Task];

def tasks_by_pr(holder: Root, full_name: str, numbers: list[int]) -> list[Task];
def tasks_by_pr_link(holder: Root, links: list[str], numbers: list[int]) -> list[Task];
def unnumbered_pr_links(holder: Root) -> list[Task];
def children_of(holder: Root, full_name: str, number: int) -> list[Task];
def earliest_synced(holder: Root, full_name: str) -> list[Task];
def step_column_peak(holder: Root, step: str) -> list[Task];

def step_column_below(holder: Root, step: str, bound: float) -> list[Task];

def step_column_above(holder: Root, step: str, bound: float) -> list[Task];

def step_column(holder: Root, step: str) -> list[Task];

def status_column_peak(holder: Root, col: str) -> list[Task];

def status_column_below(holder: Root, col: str, bound: float) -> list[Task];

def status_column_above(holder: Root, col: str, bound: float) -> list[Task];

def status_column(holder: Root, col: str) -> list[Task];
def status_peak(holder: Root, col: str) -> float;
def sort_text(text: str) -> str;
def seeded_done(t: Task) -> bool;
def task_project(t: Task) -> list[Project];
def count_task(p: Project, t: Task, delta: int);
def history_days(t: Task) -> list[str];
def shift_history(p: Project, before: list[str], after: list[str]);

def bump_week(counts: dict[str, int], day: str, delta: int);
def week_start(day: str) -> str;
def tally_totals(holder: Root) -> list[int];
def categories_of(holder: Root) -> list[str];

def note_category(holder: Root, said: str);
def forget_category(holder: Root, said: str, except_id: str);
def rehome_task(task: Task, target: Project);
def projects_box(holder: Root) -> Projects;

def roles_box(holder: Root) -> Roles;

def filter_sets_box(holder: Root) -> FilterSets;

def steps_box(holder: Root) -> WorkflowSteps;

def logs_box(holder: Root) -> Logs;

def agent_runs_box(holder: Root) -> AgentRuns;

def agents_box(holder: Root) -> Agents;

def ai_providers_box(holder: Root) -> AiProviders;

obj TaskNames {
    has projects: dict[str, str] = {};
    def project_of(t: Task) -> str;
}

def task_names(holder: Root) -> TaskNames;
def rows_from(names: TaskNames, tasks: list[Task]) -> list[TaskRow];
def hydrate_rows(holder: Root, tasks: list[Task]) -> list[TaskRow];
def step_view(s: WorkflowStep, steps: list[WorkflowStep]) -> StepView;
