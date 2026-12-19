"""The rows of the AI page's role table: the roles that own a step, then the line the others sit behind."""

import from "react" { useEffect }

def askedRole -> str;

def:pub RoleRows(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    waiting: bool,
    rowsHint: int,
    tallHint: int,
    onEdit: Callable[[str], any],
    onChanged: Callable[[], any],
) -> JsxElement;
