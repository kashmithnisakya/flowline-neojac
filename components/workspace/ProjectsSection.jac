"""The Workspace page's Projects section: create, rename, link a repository, archive."""

import from "react" { useEffect }
import from "sonner" { toast }

def normalizeRepoInput(raw: str) -> str;

def:pub ProjectsSection(
    members: list[MemberView] = [],
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
    askNew: bool = False,
    onAsked: Callable[[], any] = None,
) -> JsxElement;
