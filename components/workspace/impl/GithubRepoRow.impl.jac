impl RepoSwitch(label: str, repo: str, checked: bool, onFlip: Callable[[bool], any]) -> JsxElement {
    return <span className="flex justify-center">
        <Switch
            checked={checked}
            aria-label={label + " for " + repo}
            onCheckedChange={lambda (v: bool) { onFlip(v) }}
        />
    </span>;
}

impl GithubRepoRow(
    repo: RepoView,
    onOpen: Callable[[str], any],
    onSync: Callable[[str, bool], any],
    onDone: Callable[[str, bool], any],
    onClose: Callable[[str, bool], any],
    onLabels: Callable[[str, bool], any],
    onIssue: Callable[[str, bool], any],
) -> JsxElement {
    return <div className={REPO_COLS + " min-h-11 border-b py-1.5"}>
        <div className="min-w-0">
            <button
                type="button"
                className="num block max-w-full text-left text-ui font-medium underline-offset-2 hover:underline"
                title="Open its issues and pull requests"
                onClick={lambda { onOpen(repo.id) }}
            ><span className="block truncate">{repo.full_name}</span></button>
            <span className="meta block truncate">{repo.project_name or "No project"}</span>
        </div>
        <RepoSwitch
            label="Auto import"
            repo={repo.full_name}
            checked={repo.auto_sync}
            onFlip={lambda (v: bool) { onSync(repo.id, v) }}
        />
        <RepoSwitch
            label="Merge to Done"
            repo={repo.full_name}
            checked={repo.auto_done}
            onFlip={lambda (v: bool) { onDone(repo.id, v) }}
        />
        <RepoSwitch
            label="Done closes"
            repo={repo.full_name}
            checked={repo.auto_close}
            onFlip={lambda (v: bool) { onClose(repo.id, v) }}
        />
        <RepoSwitch
            label="Sync labels"
            repo={repo.full_name}
            checked={repo.label_sync}
            onFlip={lambda (v: bool) { onLabels(repo.id, v) }}
        />
        <RepoSwitch
            label="Create issues"
            repo={repo.full_name}
            checked={repo.auto_issue}
            onFlip={lambda (v: bool) { onIssue(repo.id, v) }}
        />
    </div>;
}
