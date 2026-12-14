"""One group of the Overview's worklist: a label saying why, its first rows, and a line for the rows it does not list."""

import from "@jac/runtime" { Link }

glob SHOW_MAX: int = 6;

def moreText(g: dict[str, any]) -> str;

def:pub NeedsGroup(group: dict[str, any]) -> JsxElement;
