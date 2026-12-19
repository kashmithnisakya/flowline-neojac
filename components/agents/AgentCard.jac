"""The picked agent under the table: its brief, repository and commands, with Edit and the canvas."""

import from "@jac/runtime" { Link }

def repoNameOf(repos: list[RepoView], id: str) -> str;

def:pub AgentCard(agent: AgentView, repos: list[RepoView], onEdit: Callable[[], any]) -> JsxElement;
