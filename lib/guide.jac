"""Getting started: the first things to do, each ticked by a fact of the workspace read,
and the door to each."""

import from "@jac/runtime" { navigate }

obj:pub GuideItem {
    has key: str,
        label: str,
        done: bool;
}

def:pub guideItems(view: any) -> list[GuideItem];
def:pub guideOpen(items: list[GuideItem], view: any) -> bool;
def:pub openGuideItem(key: str, path: str, view: any);
async def:pub noteGuide(item: str);
