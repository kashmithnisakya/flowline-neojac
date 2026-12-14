"""The setup wizard's progress, drawn as the same line bar a project's steps use."""

glob STEPS: list[str] = ["Team", "People", "How work moves"];

def:pub SetupProgress(step: int) -> JsxElement;
