"""One repository in the GitHub section: its project, how many of its switches are on,
and the way to its issues."""

import from "@jac/runtime" { Link }

def howMany(flags: list[bool]) -> str;

def:pub GithubRepoCard(repo: RepoView, onOpen: Callable[[str], any]) -> JsxElement;
