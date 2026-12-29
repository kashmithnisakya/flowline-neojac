impl GithubRepoList(
    repos: list[RepoView],
    startStep: str,
    onOpen: Callable[[str], any],
    onAdd: Callable[[], any],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement {
    first = repos[0].id if len(repos) > 0 else "";
    return <div className="flex flex-col gap-3">
        {
            for r in repos {
                <GithubRepoCard
                    key={r.id}
                    repo={r}
                    startStep={startStep}
                    startOpen={r.id == first}
                    onOpen={onOpen}
                    onFlip={onFlip}
                />
            }
        }
        <div>
            <Button size="sm" variant="outline" onClick={lambda { onAdd() }}><IconPlus
                />
                Add repository
            </Button>
        </div>
    </div>;
}
