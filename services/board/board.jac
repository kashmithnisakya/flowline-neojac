"""The board's one read: everything the Board page renders, for one project."""

obj BoardData {
    has rows: list[TaskRow],
        has_more: bool,
        older: int,
        project_id: str,
        categories: list[str],
        projects: list[Project],
        steps: list[StepView],
        repos: list[RepoView],
        roles: list[RoleView],
        github_connected: bool,
        webhook_live: bool,
        flow_name: str,
        template_key: str,
        github: GithubConnectionView,
        filter_sets: list[FilterSetView],
        board_filters: dict[str, str],
        board_set: str,
        board_saved: bool,
        guide: GuideView,
        ai_open: int = 0,
        chat_needs_key: bool = False;
}

walker:prot BoardSnapshot {
    has page: int = 1,
        page_size: int = 500,
        done_days: int = 7,
        project_id: str = "",
        with_workspace: bool = False,
        reports: list[BoardData] = [];

    can gather with Root entry;
}
