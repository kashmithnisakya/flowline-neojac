"""The roster walkers: the roles and the repositories a workspace reads."""

def read_roles(box: Roles) -> list[RoleView];

walker:prot ListRoles {
    has reports: list[list[RoleView]] = [];

    can start with Root entry;

    can gather with Roles entry;
}

def read_repos(holder: Root) -> list[RepoView];

walker:prot ListRepos {
    has reports: list[list[RepoView]] = [];

    can gather with Root entry;
}

walker:prot AddRepo {
    has full_name: str,
        project_id: str = "",
        reports: list[RepoView] = [];

    can add with Root entry;
}

walker:prot RemoveRepo {
    has repo_id: str;

    can find with Root entry;
    can remove with Repo entry;
}
