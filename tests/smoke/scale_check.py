#!/usr/bin/env python3
"""Refuse a size that is off the design scale in the app's own sources.

Usage: python3 tests/smoke/scale_check.py [repo root]

Type (#86): six roles, text-meta 12, text-ui 13, text-reading 15, text-section 17,
text-page 22 and text-display 34. A bracket size (text-[13px]) or a Tailwind size name
(text-sm) in components/, pages/, lib/ or main.jac fails, and so does a font-size in
styles/global.css that is not one of the six. A clamp() that starts at 34px or more is
display type, in a rule or in a class. components/ui/ is the registry's and is not read: the theme in
styles/global.css puts its Tailwind names on the same scale.
"""
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
ROLES = ("meta", "ui", "reading", "section", "page", "display")
TYPE_PX = (12, 13, 15, 17, 22, 34)
SIZE_CLASS = re.compile(
    r"(?<![\w\-/.])(?:[a-z0-9\-\[\]=&>_*.]+:)*text-"
    r"(\[(?:length:)?[^\]\s]*\d(?:px|rem|em)[^\]\s]*\]|(?:xs|sm|base|lg|xl|[2-9]xl)\b(?![\-/\w]))"
)
FONT_SIZE = re.compile(r"font-size:\s*([^;]+);")


def own_sources(root):
    for top in ("components", "pages", "lib"):
        for folder, _, names in sorted(os.walk(os.path.join(root, top))):
            if os.path.relpath(folder, root).split(os.sep)[:2] == ["components", "ui"]:
                continue
            for name in sorted(names):
                if name.endswith(".jac"):
                    yield os.path.join(folder, name)
    yield os.path.join(root, "main.jac")
    yield os.path.join(root, "styles", "global.css")


def css_size_ok(value):
    value = value.strip()
    fixed = re.fullmatch(r"(\d+(?:\.\d+)?)px", value)
    if fixed:
        return float(fixed.group(1)) in TYPE_PX
    fluid = re.match(r"clamp\(\s*(\d+(?:\.\d+)?)px", value)
    return bool(fluid) and float(fluid.group(1)) >= TYPE_PX[-1]


def type_problems(root):
    found = []
    for path in own_sources(root):
        rel = os.path.relpath(path, root)
        with open(path, encoding="utf-8") as handle:
            for number, line in enumerate(handle, 1):
                css = rel.endswith(".css")
                for match in SIZE_CLASS.finditer(line if not css or "@apply" in line else ""):
                    value = match.group(1).strip("[]").replace("length:", "").replace(",", ", ")
                    if not (value.startswith("clamp(") and css_size_ok(value)):
                        found.append(f"{rel}:{number}: {match.group(0)} is not a type role")
                if css:
                    for match in FONT_SIZE.finditer(line):
                        if not css_size_ok(match.group(1)):
                            found.append(f"{rel}:{number}: font-size {match.group(1).strip()} is off the scale")
    return found


def main():
    root = os.path.abspath(ROOT)
    problems = type_problems(root)
    for line in problems:
        print(line)
    if problems:
        names = ", ".join("text-" + role for role in ROLES)
        print(f"scale check: FAIL, {len(problems)} type size(s) off the scale. Use {names}.")
        return 1
    print("scale check: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
