"""The project walkers: list, save and archive a workspace's projects."""

def read_projects(box: Projects) -> list[Project];

walker:prot ListProjects {
    has reports: list[list[Project]] = [];
    can start with Root entry;
    can gather with Projects entry;
}

walker find_project {
    has project_id: str = "";

    can locate with Root entry;
}

walker:prot SaveProject {
    has project_id: str = "",
        name: str = "",
        description: str = "",
        reports: list[Project] = [];

    can start with Root entry;
    can create with Projects entry;

    can update with Project entry;
}

walker:prot ArchiveProject(find_project) {
    can archive with Project entry;
}

walker:prot SetMainRepo(find_project) {
    has repo_id: str = "";

    can choose with Project entry;
}

walker:prot SetOnItsOwn(find_project) {
    has on_its_own: bool = False;

    can choose with Project entry;
}
