"""The burn-up chart's marks: a line per series, a dot on the newest and the hovered week, and the end values."""

def valY(v: int, top: int) -> float;

def linePath(values: list[int], top: int) -> str;

def Dot(i: int, n: int, v: int, top: int, color: str) -> JsxElement;

def:pub BurnUpPlot(series: list[dict[str, any]], top: int, hover: int) -> JsxElement;
