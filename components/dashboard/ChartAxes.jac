"""The parts the Overview's charts share: the axis top, the y labels, the gridlines and the week labels."""

def:pub niceTop(values: list[int]) -> int;
def:pub YAxis(values: list[int], plotH: str) -> JsxElement;

def:pub Gridlines -> JsxElement;
def:pub XLabels(labels: list[str], gutter: str) -> JsxElement;
