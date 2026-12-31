"""Setup's four steps in a row: those done ticked, the one in hand in ink, the rest to
come."""

glob:pub SETUP_STEPS: list[list[str]] = [
    ["workspace", "Workspace"],
    ["github", "GitHub"],
    ["agents", "Agents"],
    ["tests", "Tests"],
];

def:pub SetupStepper(at: str) -> JsxElement;
