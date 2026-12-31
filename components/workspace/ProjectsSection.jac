"""Settings › Projects: the workspace's projects, each opening its own Settings tab, and
the door to a new project."""

import from "@jac/runtime" { navigate }

def:pub ProjectsSection(
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement;
