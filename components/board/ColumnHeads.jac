"""The board's column labels from lg up, above every step group, each with a handle that resizes its column."""

import from "react" { useEffect }

glob LABELS: list[str] = ["Task", "People", "Due", "GitHub", "AI"];

def:pub ColumnHeads -> JsxElement;
