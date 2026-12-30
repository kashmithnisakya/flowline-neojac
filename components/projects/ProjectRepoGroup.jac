"""A project's Repositories group: its repositories, and the link to one more from what
the GitHub App can see."""

import from "sonner" { toast }

def:pub ProjectRepoGroup(
    project: Project,
    repos: list[RepoView],
    connected: bool,
    asks: int,
    onChanged: Callable[[], any],
) -> JsxElement;
