"""A board row's data cells from lg up: the due date, the GitHub number and the AI chip."""

glob:pub GROUP_COLUMNS: str = "grid-cols-(--row-cols)",
         ROW_COLUMNS: str = "lg:grid-cols-(--row-cols)";

def:pub githubColumn(rows: list[TaskRow], connected: bool) -> bool;
def:pub aiColumn(rows: list[TaskRow], steps: list[StepView]) -> bool;

def:pub roleOf(owner: str) -> str;

def:pub TaskCells(task: TaskRow, today: str) -> JsxElement;
