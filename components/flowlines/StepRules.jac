"""A step's entry rules in the inspector: a task lands there only with a due date, or only with a pull request."""

glob RULES: list[dict[str, str]] = [
    {"key": "needs_due_date", "text": "Needs a due date"},
    {"key": "needs_pr", "text": "Needs a pull request"},
];

def:pub StepRules(
    needsDue: bool = False, needsPr: bool = False, onRule: Callable[[str, bool], any] = None
) -> JsxElement;
