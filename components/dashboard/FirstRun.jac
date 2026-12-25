"""The Overview's first-run checklist: the page body while nothing can be counted, a side panel after that."""

import from "@jac/runtime" { Link }

def:pub FirstRun(title: str, items: list[dict[str, any]]) -> JsxElement;
