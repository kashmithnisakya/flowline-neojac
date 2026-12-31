impl ProjectRepos(
    repos: list[RepoView],
    mainRepo: str,
    onMain: Callable[[str], any],
    onRemove: Callable[[str], any],
) -> JsxElement {
    several = len(repos) > 1;
    if len(repos) == 0 {
        return <p className="px-4 py-3 text-ui text-text-secondary">
            No repository yet. An agent needs one to clone.
        </p>;
    }
    return <div>
        <ul className="divide-y">
            {
                for r in repos {
                    <li
                        key={r.id}
                        data-project-repo={r.full_name}
                        className="flex min-h-12 items-center gap-3 px-4 py-2"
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
                            } else {
                                <span
                                    key="clone"
                                    className="meta"
                                >Agents clone this one</span>
                            }
                        }
                        <Button
                            variant="outline"
                            size="sm"
                            aria-label={"Remove " + r.full_name}
                            onClick={lambda { launch(onRemove(r.id)); }}
                        >Remove</Button>
                    </li>
                }
            }
        </ul>
        {
            if several {
                <p key="why" className="meta border-t px-4 py-2">
                    When a task came from no issue, its agents clone the main repository. The chat reads it too.
                </p>
            }
        }
    </div>;
}
