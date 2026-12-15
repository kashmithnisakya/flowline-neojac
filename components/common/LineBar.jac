"""The step line under a project's header: every step with its count and load, the one in view marked, a click away."""

import from "react" { useEffect }

glob HOLD_MS: int = 2000,
     INPUTS: list[str] = ["wheel", "touchstart", "keydown", "pointerdown"];

def jump(key: str) -> bool;

def stepInView(keys: list[str]) -> str;

def keepShown(line: any, key: str);

def busiest(counts: list[int]) -> int;

def:pub LineBar(
    name: str,
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    ai: list[bool] = [],
) -> JsxElement;
