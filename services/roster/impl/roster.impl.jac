impl read_roles(box: Roles) -> list[RoleView] {
    rows: list[RoleView] = [];
    for r in [box --> [?:Role]] {
        rows.append(role_view(r));
    }
    rows.sort(key=lambda (r: RoleView) { r.sort_order });
    return rows;
}

impl ListRoles.start with Root entry {
    visit [here --> [?:Roles]] else {
        report [];
    }
}

impl ListRoles.gather with Roles entry {
    report read_roles(here);
}

impl read_repos(holder: Root) -> list[RepoView] {
    rows: list[RepoView] = [];
    for r in [holder --> [?:Repo]] {
        rows.append(repo_view(r));
    }
    rows.sort(key=lambda (r: RepoView) { r.full_name });
    return rows;
}

impl ListRepos.gather with Root entry {
    report read_repos(here);
}

impl AddRepo.add with Root entry {
    fn = self.full_name.strip();
    if not fn or not valid_full_name(fn) {
        disengage;
    }
    found = resolve(self.project_id);
    if not isinstance(found, Project) or not owned(here, found) or not found.active {
        disengage;
    }
    proj: Project = found;
    existing = [here --> [?:Repo, full_name == fn]];
    target: Repo = existing[0]
        if existing
        else Repo(full_name=fn, auto_sync=True, auto_done=True);
    if not existing {
        here ++> target;
        on_attached(here, target);
    }
    if not [edge proj ->:HasRepo:-> target] {
        for e in [edge target <-:HasRepo:<-] {
            del e;
        }
        if target.auto_issue and any([r.auto_issue for r in [proj ->:HasRepo:->]]) {
            target.auto_issue = False;
        }
        proj +>:HasRepo():+> target;
    }
    report repo_view(target);
}

impl RemoveRepo.find with Root entry {
    target = resolve(self.repo_id);
    if isinstance(target, Repo) and owned(here, target) {
        chosen: Repo = target;
        visit [chosen];
    }
}

impl RemoveRepo.remove with Repo entry {
    gone = jid(here);
    doomed = here;
    del doomed;
    drop_repo_lists(gone);
    report {"deleted": gone};
    disengage;
}
