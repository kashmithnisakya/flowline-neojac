"""The flow line's sizes: each station's measured box, each arrow's label, and how each wire is drawn."""

glob AI_CHIP_H: float = 28.0,
     WORDS_H: float = 38.0,
     UNIT_PAD_X: float = 8.0;
def labelOf(s: StepView, i: int) -> dict[str, any];
def:pub lineUnits(steps: list[StepView]) -> dict[str, any];
def:pub wireLooks(
    wires: list[dict[str, any]], labels: dict[str, dict[str, any]], selectedId: str
) -> list[dict[str, any]];
