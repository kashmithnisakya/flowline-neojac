impl link_roles(m: Member, names: list[str], rbox: Roles) {
    for e in [edge m ->:HasRole:->] {
        del e;
    }
    known: list[Role] = [rbox --> [?:Role]];
    peak = 0.0;
    for r in known {
        if r.sort_order > peak {
            peak = r.sort_order;
        }
    }
    linked: list[str] = [];
    for n in names {
        said = n.strip();
        if not said {
            continue;
        }
        target = role_named(known, said);
        if not target {
            peak = peak + 1024.0;
            target = rbox ++> Role(name=said, sort_order=peak);
            known.append(target);
        }
        if jid(target) not in linked {
            linked.append(jid(target));
            m +>:HasRole():+> target;
        }
    }
}

impl read_members(box: Members) -> list[MemberView] {
    rows: list[MemberView] = [];
    for m in [box --> [?:Member]] {
        rows.append(member_view(m));
    }
    rows.sort(key=lambda (m: MemberView) { m.name });
    return rows;
}

impl ListMembers.start with Root entry {
    visit [here --> [?:Members]] else {
        report [];
    }
}

impl ListMembers.gather with Members entry {
    report read_members(here);
}

impl find_member.locate with Root entry {
    target = resolve(self.member_id);
    if isinstance(target, Member) and owned(here, target) {
        chosen: Member = target;
        visit [chosen];
    }
}

impl SaveMember.start with Root entry {
    if not self.first_name.strip() {
        disengage;
    }
    if self.member_id {
        target = resolve(self.member_id);
        if isinstance(target, Member) and owned(here, target) {
            chosen: Member = target;
            visit [chosen];
        }
    } else {
        visit members_box(here);
    }
}

impl SaveMember.create with Members entry {
    fresh = here ++> Member(
        first_name=self.first_name.strip(),
        last_name=self.last_name.strip(),
        email=self.email,
        github_username=self.github_username,
        tags=[t.strip() for t in self.tags if t.strip()],
        color=self.color,
    );
    on_attached(root, fresh);
    link_roles(fresh, self.roles, roles_box(root));
    report member_view(fresh);
}

impl SaveMember.update with Member entry {
    here.first_name = self.first_name.strip();
    here.last_name = self.last_name.strip();
    link_roles(here, self.roles, roles_box(root));
    here.email = self.email;
    here.github_username = self.github_username;
    here.tags = [t.strip() for t in self.tags if t.strip()];
    here.color = self.color;
    report member_view(here);
    disengage;
}

impl SetMemberRoles.set_roles with Member entry {
    link_roles(here, self.roles, roles_box(root));
    report member_view(here);
    disengage;
}

impl ArchiveMember.archive with Member entry {
    here.active = False;
    me = jid(here);
    for t in [here <-:AssignedTo:<- [?:Task, status != "Done"]] {
        for e in [edge t ->:AssignedTo:->] {
            del e;
        }
        t.assignee_ids = [who for who in t.assignee_ids if who != me];
    }
    report {"archived": me};
    disengage;
}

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

impl SaveRole.start with Root entry {
    if not self.name.strip() {
        disengage;
    }
    visit roles_box(here);
}

impl SaveRole.save with Roles entry {
    said = self.name.strip();
    wanted = self.new_name.strip();
    roles = [here --> [?:Role]];
    target = role_named(roles, said);
    if target and self.must_be_new {
        report {"ok": False, "error": "name_taken", "name": target.name};
        disengage;
    }
    if wanted and wanted != said {
        others = [r for r in roles if not target or jid(r) != jid(target)];
        twin = role_named(others, wanted);
        if twin {
            report {"ok": False, "error": "name_taken", "name": twin.name};
            disengage;
        }
    }
    if not target {
        peak = 0.0;
        for r in roles {
            if r.sort_order > peak {
                peak = r.sort_order;
            }
        }
        target = here ++> Role(name=said, sort_order=peak + 1024.0);
        on_attached(root, target);
    }
    if self.touch_blurb {
        target.blurb = self.blurb.strip();
    }
    if self.color {
        target.color = self.color;
    }
    if wanted and wanted != target.name {
        was = target.name;
        target.name = wanted;
        for s in steps_of(root) {
            if s.owner == was {
                s.owner = wanted;
            }
        }
    }
    report {"ok": True, "role": encode(role_view(target))};
}

impl DeleteRole.start with Root entry {
    said = self.name.strip();
    if not said {
        disengage;
    }
    visit [here --> [?:Roles]] else {
        self.clear_owners(here, said);
        report {"ok": True, "deleted": said};
    }
}

impl DeleteRole.remove with Roles entry {
    said = self.name.strip();
    for r in [here --> [?:Role]] {
        if r.name == said {
            for x in [r --> [?:Responsibility]] {
                del x;
            }
            del r;
        }
    }
    self.clear_owners(root, said);
    report {"ok": True, "deleted": said};
}

impl DeleteRole.clear_owners(holder: Root, said: str) {
    for s in steps_of(holder) {
        if s.owner == said {
            s.owner = "";
        }
    }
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
    target: Repo = existing[0] if existing else Repo(full_name=fn);
    if not existing {
        here ++> target;
        on_attached(here, target);
    }
    if not [edge proj ->:HasRepo:-> target] {
        for e in [edge target <-:HasRepo:<-] {
            del e;
        }
        proj +>:HasRepo():+> target;
    }
    report repo_view(target);
}

impl RemoveRepo.remove with Root entry {
    target = resolve(self.repo_id);
    if isinstance(target, Repo) and owned(here, target) {
        gone = jid(target);
        del target;
        drop_repo_lists(gone);
        report {"deleted": gone};
    }
}
