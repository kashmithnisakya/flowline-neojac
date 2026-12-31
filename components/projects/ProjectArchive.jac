"""A project's Archive row on its Settings tab: what archiving keeps, asked first, then
the board."""

import from "sonner" { toast }
import from "@jac/runtime" { navigate }

def archiveWords(repos: list[RepoView]) -> str;

def:pub ProjectArchive(project: Project, repos: list[RepoView]) -> JsxElement;
