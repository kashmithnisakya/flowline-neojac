"""The roadmap's first-load rows, shaped like the step groups the last visit in this browser had."""

glob PH_WIDTHS: list[str] = ["w-3/5", "w-2/5", "w-1/2", "w-[70%]"],
     PH_LEFT: list[str] = ["8%", "31%", "26%", "44%", "52%", "18%", "61%", "35%"],
     PH_BAR: list[str] = ["24%", "18%", "32%", "24%", "28%", "20%", "26%", "36%"];

def cachedGroups(fallback: int) -> list[int];

def:pub RoadmapSkeleton(fallback: int) -> JsxElement;
