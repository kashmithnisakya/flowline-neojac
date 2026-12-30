"""A project's own group on its Settings tab: its name and description, and Archive."""

import from "sonner" { toast }

def:pub ProjectBasics(
    project: Project, repos: list[RepoView], onChanged: Callable[[], any]
) -> JsxElement;
