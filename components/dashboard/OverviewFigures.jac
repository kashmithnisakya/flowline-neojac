"""The Overview's four figures as cards, two by two when narrow: each value, its label,
its change and its line."""

glob FIGURE_LABELS: list[str] = [
    "Done this week",
    "Added this week",
    "Open",
    "Overdue",
];

def FigureNote(c: dict[str, any]) -> JsxElement;

def:pub OverviewFigures(
    figures: list[dict[str, any]], placeholder: bool = False
) -> JsxElement;
