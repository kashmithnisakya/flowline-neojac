"""The phone's More sheet above its settings: Agents with how many are at work, and the
help and docs."""

import from "@jac/runtime" { Link }

glob MORE_ROW: str = "flex min-h-11 w-full items-center gap-3 px-4 text-left "
    "text-reading transition-colors hover:bg-bg-hover";

def:pub MoreTop -> JsxElement;
