"""The Keyboard sheet: every key the app answers, grouped by where it works and named
for this machine."""

import from "react" { useEffect }

glob PLACE: dict[str, str] = {"board": "sm:col-start-2 sm:row-span-3 sm:row-start-1"},
     ROW: str = "grid min-h-8 grid-cols-[5rem_minmax(0,1fr)] items-center gap-3 "
         "border-t py-1",
     CAP: str = "kbd h-5 min-w-5 px-1 font-sans text-meta text-text-secondary";

def KeyCap(combo: str) -> JsxElement;

def KeyGroup(group: str, title: str) -> JsxElement;

def:pub KeyboardSheet(open: bool, onOpenChange: Callable[[bool], any]) -> JsxElement;
