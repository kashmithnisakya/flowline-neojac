"""The project the board, the flow line and the roadmap are scoped to, kept in this browser."""

glob:pub PROJECT_KEY: str = "flowline_project";
def:pub currentProject -> str;
def:pub pickProject(projectId: str);
