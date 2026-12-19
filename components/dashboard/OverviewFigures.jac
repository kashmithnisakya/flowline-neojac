"""The Overview's four figures in one panel, two by two when narrow, each with its change and its line."""

glob FIGURE_LABELS: list[str] = ["Done this week", "Added this week", "Open", "Overdue"],
     RULES: list[str] = [
         "border-r border-b @min-[40rem]:border-b-0",
         "border-b @min-[40rem]:border-r @min-[40rem]:border-b-0",
         "border-r",
         "",
     ];

def FigureNote(c: dict[str, any]) -> JsxElement;

def:pub OverviewFigures(figures: list[dict[str, any]], placeholder: bool = False) -> JsxElement;
