impl ProjectsSection(
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement {
    def openCreate {
        openSettings("projects", "new");
    }
    def openProject(p: Project) {
        navigate("/project?id=" + jid(p));
    }

    active = [p for p in projects if p.active];
    openCounts: dict[str, int] = {};
    for p in projects {
        openCounts[jid(p)] = p.task_total - p.done_total;
    }

    def loadFrame -> JsxElement {
        return <ProjectTable
            projects={[]}
            repos={[]}
            openCounts={{}}
            countsReady={False}
            onOpen={openProject}
            placeholder={3}
        />;
    }

    return <SectionPanel
        section="projects"
        title="Projects"
        help="Every task belongs to one project. Open one for its repositories, its GitHub switches and its agents."
        flush={True}
    >
        <Reveal ready={not loading} frame={loadFrame()}>
            <div key="rows">
                <ProjectTable
                    projects={active}
                    repos={repos}
                    openCounts={openCounts}
                    countsReady={not loading}
                    onOpen={openProject}
                    onCreate={openCreate}
                />
            </div>
        </Reveal>
        <AddRow label="New project" onAdd={openCreate} />
    </SectionPanel>;
}
