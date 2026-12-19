"""One figure's last weeks as a small neutral line that ends in a dot on the newest week."""

glob SPARK_W: int = 72,
     SPARK_H: int = 24,
     SPARK_PAD: int = 3;

def sparkPoints(values: list[int]) -> list[list[float]];

def:pub Spark(values: list[int], label: str) -> JsxElement;
