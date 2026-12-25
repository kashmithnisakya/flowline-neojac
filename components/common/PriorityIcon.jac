"""Priority as three ascending bars filled to the level, with High alone in the danger colour."""

glob LEVEL: dict[str, int] = {"High": 3, "Medium": 2, "Low": 1};

def:pub PriorityIcon(priority: str = "Medium", size: int = 14) -> JsxElement;
