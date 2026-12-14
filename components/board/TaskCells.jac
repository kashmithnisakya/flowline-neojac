"""A board row's data cells from lg up: people, due date, the GitHub number and the AI chip."""

glob:pub GROUP_COLUMNS: str = "grid-cols-(--row-cols)",
         ROW_COLUMNS: str = "lg:grid-cols-(--row-cols)";

def:pub TaskCells(task: TaskRow, today: str) -> JsxElement;
