impl ProjectSettings(
    project: Project,
    repos: list[RepoView],
    connected: bool,
    items: list[ReadyItem],
    asks: int,
    onChanged: Callable[[], any],
    onAct: Callable[[str], any],
) -> JsxElement {
    return <div
        data-project-settings={jid(project)}
        className="grid items-start gap-8 lg:grid-cols-[minmax(0,1fr)_minmax(0,26rem)]"
    >
        <div className="flex min-w-0 flex-col gap-6">
            <ProjectRepoGroup
                project={project}
                repos={repos}
                connected={connected}
                asks={asks}
                onChanged={onChanged}
            />
            {
                for r in repos {
                    <RepoSwitches key={r.id} repo={r} onChanged={onChanged} />
                }
            }
            <SettingsGroup title="Agents on this project" group="agents">
                <OnItsOwn
                    projectId={jid(project)}
                    on={project.on_its_own}
                    onChanged={onChanged}
                />
            </SettingsGroup>
            <ProjectBasics project={project} repos={repos} onChanged={onChanged} />
        </div>
        <ReadyList items={items} elsewhere="on the Agents page" onAct={onAct} />
    </div>;
}
