"""How the board moves: a moved row travels to where it lands, and an opened row's title flies to the sheet's."""

glob SLIDE_PX: float = 72.0,
     WATCH_MS: int = 500,
     SPRING: str = "cubic-bezier(0.3, 1.25, 0.45, 1)",
     SHEET_EASE: str = "cubic-bezier(0.32, 0.72, 0, 1)";

def:pub travel(taskId: str, toKey: str);
def:pub flyTitle(taskId: str);
def still -> bool;
def token(name: str, fallback: str) -> str;
def msOf(name: str, fallback: str) -> float;
def moveTime -> float;
def roomFoot -> float;
def flashOn(el: any);
def flash(key: str);
def copyOf(row: any) -> any;
def fly(el: any, frames: list[any], ease: str, after: any);
def slideOut(ghost: any, first: any, goal: any, lands: bool);
def shown(taskId: str, toKey: str, old: any, first: any, ghost: any) -> bool;
def lineOf(look: any) -> float;
def titleCopy(src: any, look: any, first: any) -> any;
def landTitle(ghost: any, field: any, first: any, look: any);
