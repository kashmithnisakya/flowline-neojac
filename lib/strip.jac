"""A strip that scrolls sideways: which of its sides have more to show, and an item kept clear of them."""

glob:pub STRIP_FADE: int = 24;

def:pub sidesWithMore(strip: any) -> str;
def:pub markSides(strip: any);
def:pub watchStrip(strip: any, keep: str = "") -> any;
def:pub showItem(strip: any, item: any, smooth: bool = True);
