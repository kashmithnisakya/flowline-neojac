"""The agent dialog's step for one that works in a repository: the coding agent, the repository, its commands."""

def:pub StepRunsOn(
    draft: dict[str, any],
    repos: list[RepoView],
    models: list[list[str]],
    onField: Callable[[str, any], any],
    onGoKeys: Callable[[], any],
) -> JsxElement;
