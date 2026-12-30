impl ProjectRepoGroup(
    project: Project,
    repos: list[RepoView],
    connected: bool,
    asks: int,
    onChanged: Callable[[], any],
) -> JsxElement {
    has picking: bool = False,
        rows: list[GhRepoRow] = [],
        loading: bool = False,
        attaching: str = "",
        query: str = "";

    can with [asks] entry {
        if asks > 0 {
            launch(open());
        }
    }

    pid = jid(project);

    async def open {
        if not connected {
            openSettings("github", "");
            return;
        }
        picking = True;
        loading = True;
        rows = await pickableRepos();
        loading = False;
    }
    async def attach(full: str) {
        attaching = full;
        problem = await linkRepo(full, pid, True);
        attaching = "";
        if problem {
            toast.error(problem);
            return;
        }
        picking = False;
        await onChanged();
    }
    async def main(rid: str) {
        await makeMainRepo(pid, rid);
        await onChanged();
    }
    async def remove(rid: str) {
        if await removeRepo(rid) {
            await onChanged();
        }
    }

    return <>
        <SettingsGroup title="Repositories" group="repos">
            <ProjectRepos
                repos={repos}
                mainRepo={project.main_repo}
                onMain={main}
                onRemove={remove}
            />
            <AddRow
                label={"Link a repository" if connected else "Connect GitHub to link one"}
                pad="px-4"
                onAdd={lambda { launch(open()); }}
            />
        </SettingsGroup>
        <RepoPicker
            open={picking}
            query={query}
            rows={rows}
            loading={loading}
            projects={[project]}
            projectId={pid}
            attaching={attaching}
            onQuery={lambda (v: str) { query = v; }}
            onProject={lambda (v: str) { query = query; }}
            onAttach={attach}
            onOpenChange={lambda (o: bool) { picking = o; }}
        />
    </>;
}
