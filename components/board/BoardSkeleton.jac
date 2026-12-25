"""The board's first-load frame: the flow line strip and a group per step the last visit saw."""

glob WIDTHS: list[str] = ["w-3/5", "w-2/5", "w-1/2", "w-[45%]"];
def:pub rememberGroups(n: int);

def guessGroups -> int;

def:pub BoardSkeleton -> JsxElement;
