"""The plan a coding agent sent: its entries, each done, under way or not started. Nothing without a plan."""

def PlanMark(status: str) -> JsxElement;
def planWord(status: str) -> str;

def:pub RunPlan(entries: list[PlanEntry], live: bool) -> JsxElement;
