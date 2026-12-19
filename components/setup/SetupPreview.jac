"""Setup's live picture of what the answers make: the workspace, its first project, its people and steps."""

def stepsOf(choice: str) -> list[dict[str, any]];
def previewLabel(org: str, project: str, people: list[str], steps: list[dict[str, any]]) -> str;

def:pub SetupPreview(
    org: str, project: str, people: list[str], choice: str, loading: bool = False
) -> JsxElement;
