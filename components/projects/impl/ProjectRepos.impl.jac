impl ProjectRepos(
    repos: list[RepoView],
    mainRepo: str,
    onMain: Callable[[str], any],
    onRemove: Callable[[str], any],
) -> JsxElement {
    several = len(repos) > 1;
    return <div className="grid gap-2">
        <ul className="surface divide-y">
            {
                for r in repos {
                    <li
                        key={r.id}
                        data-project-repo={r.full_name}
                        className="flex items-center gap-2 px-3 py-1 max-lg:min-h-11"
                    >
                        <span className="num min-w-0 flex-1 truncate text-ui">
                            {r.full_name}
                        </span>
                        {
                            if several {
                                <Button
                                    key="main"
                                    variant="ghost"
                                    size="sm"
                                    className={"font-normal text-text-secondary hover:bg-transparent" if r.id == mainRepo else ""}
                                    aria-label={("Main: " if r.id == mainRepo else "Make main: ") + r.full_name}
                                    aria-disabled={r.id == mainRepo}
                                    onClick={lambda {
                                        if r.id != mainRepo {
                                            launch(onMain(r.id));
                                        }
                                    }}
                                >{"Main" if r.id == mainRepo else "Make main"}</Button>
                            }
                        }
                        <Button
                            variant="ghost"
                            size="sm"
                            className="text-muted-foreground"
                            aria-label={"Remove " + r.full_name}
                            onClick={lambda { launch(onRemove(r.id)); }}
                        >
                                Remove
                            </Button>
                    </li>
                }
            }
        </ul>
        {
            if several {
                <p key="why" className="meta">
                    When a task came from no issue, its agents read the main repository. The chat reads it too.
                </p>
            }
        }
    </div>;
}
