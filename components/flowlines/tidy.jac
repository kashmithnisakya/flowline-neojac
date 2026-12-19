"""Tidy for the flow line: the steps laid left to right in the board's order, a side trip under its step."""

glob TIDY_X: float = 60.0,
     TIDY_Y: float = 60.0,
     TIDY_COL: float = 340.0,
     TIDY_ROW: float = 200.0,
     TIDY_STRAIGHT: int = 4;

def boardOrder(steps: list[StepView]) -> list[StepView];
def neighbours(steps: list[StepView]) -> dict[str, list[str]];
def:pub tidyLayout(steps: list[StepView]) -> dict[str, list[float]];
def:pub movedBy(steps: list[StepView], places: dict[str, list[float]]) -> list[str];
