impl GithubRepoList(
    repos: list[RepoView], onOpen: Callable[[str], any], onAdd: Callable[[], any]
) -> JsxElement {
    return <div className="flex flex-col gap-3">
        {
            for r in repos {
                <GithubRepoCard key={r.id} repo={r} onOpen={onOpen} />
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
