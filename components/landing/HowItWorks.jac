"""The landing page's how it works: three steps from a connected repository to an
agent's report."""

glob HOW_STEPS: list[list[str]] = [
    [
        "Connect GitHub",
        "Install the GitHub App on the repositories you pick. Their issues land in "
        "Incoming.",
    ],
    [
        "Validate and pick",
        "Date and prioritise an issue, then move it on. Each step names the role that "
        "owns it.",
    ],
    [
        "Agents report back",
        "Pick Claude or Codex, add your own key, and each role's agent runs on the "
        "tasks that reach its steps. A run shows its plan, its steps and a summary on "
        "the task.",
    ],
];

def:pub HowItWorks -> JsxElement;
