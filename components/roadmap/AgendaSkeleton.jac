"""The phone roadmap's first-load rows, shaped like the parts the last visit in this browser had."""

glob PH_TITLES: list[str] = ["w-3/5", "w-4/5", "w-1/2", "w-[70%]"],
     PH_BARS: list[str] = ["w-2/5", "w-1/4", "w-3/5", "w-1/3"];

def cachedParts(fallback: int) -> list[int];

def:pub AgendaSkeleton(fallback: int) -> JsxElement;
