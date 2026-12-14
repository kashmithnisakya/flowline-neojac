"""Small browser helpers: class names joined, an estimate as text and back, and a repository name tidied."""

import from "clsx" { clsx }
import from "tailwind-merge" { twMerge }

def:pub cn(*inputs: any) -> str;
def:pub fmtEstimate(n: float) -> str;
def:pub parseEstimate(raw: str) -> float;
def:pub normalizeRepoInput(raw: str) -> str;
