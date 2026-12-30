"""Settings › Projects: rename, link a repository, archive, and the door to a new
project."""

import from "sonner" { toast }

def normalizeRepoInput(raw: str) -> str;

def:pub ProjectsSection(
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement;
