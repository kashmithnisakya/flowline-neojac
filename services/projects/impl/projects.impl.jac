impl read_projects(box: Projects) -> list[Project] {
    rows = [box --> [?:Project]];
    rows.sort(key=lambda (p: Project) { p.name });
    return rows;
}

impl ListProjects.start with Root entry {
    visit [here --> [?:Projects]] else {
        report [];
    }
}

impl ListProjects.gather with Projects entry {
    report read_projects(here);
}

impl find_project.locate with Root entry {
    target = resolve(self.project_id);
    if isinstance(target, Project) and owned(here, target) {
        chosen: Project = target;
        visit [chosen];
    }
}

impl SaveProject.start with Root entry {
    if not self.name.strip() {
        disengage;
    }
    if self.project_id {
        target = resolve(self.project_id);
        if isinstance(target, Project) and owned(here, target) {
            chosen: Project = target;
            visit [chosen];
        }
    } else {
        visit projects_box(here);
    }
}

impl SaveProject.create with Projects entry {
    fresh = here ++> Project(
        name=self.name.strip(),
        description=self.description,
        created_at=now_iso(),
        tallies_at=now_iso(),
        history_at=now_iso(),
        keys_at=now_iso(),
    );
    on_attached(root, fresh);
    report fresh;
}

impl SaveProject.update with Project entry {
    here.name = self.name.strip();
    here.description = self.description;
    report here;
}

impl ArchiveProject.archive with Project entry {
    here.active = False;
    report {"archived": jid(here)};
    disengage;
}

impl SetMainRepo.choose with Project entry {
    held = [jid(r) for r in [here ->:HasRepo:-> [?:Repo]]];
    if self.repo_id not in held {
        report {
            "ok": False,
            "error": "not_found",
            "message": "That repository is not one of the project's.",
        };
        disengage;
    }
    here.main_repo = self.repo_id;
    report {"ok": True};
    disengage;
}

impl SetOnItsOwn.choose with Project entry {
    if self.on_its_own {
        ensure_verdicts(root);
    }
    here.on_its_own = self.on_its_own;
    report {"ok": True, "on_its_own": here.on_its_own};
    disengage;
}
