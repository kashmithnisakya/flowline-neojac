"""Small browser helpers: class names joined, an estimate as text and back, and a
repository name tidied."""

import from "clsx" { clsx }
import from "tailwind-merge" { extendTailwindMerge }

glob TYPE_ROLES: list[str] = ["meta", "ui", "reading", "section", "page", "display"],
     mergeClasses: any = extendTailwindMerge({
         "extend": {"theme": {"text": TYPE_ROLES}},
     });

def:pub cn(*inputs: any) -> str;
def:pub fmtEstimate(n: float) -> str;
def:pub parseEstimate(raw: str) -> float;
def:pub normalizeRepoInput(raw: str) -> str;
