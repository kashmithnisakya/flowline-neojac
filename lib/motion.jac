"""How a moved board row travels: from where it was to where it lands, or out toward a step that is not in view."""

glob SLIDE_PX: float = 72.0,
     WATCH_MS: int = 500,
     SPRING: str = "cubic-bezier(0.3, 1.25, 0.45, 1)";

def:pub travel(taskId: str, toKey: str);
def still -> bool;
def token(name: str, fallback: str) -> str;
def moveTime -> float;
def roomFoot -> float;
def flashOn(el: any);
def flash(key: str);
def copyOf(row: any) -> any;
def fly(el: any, frames: list[any], ease: str, after: any);
def slideOut(ghost: any, first: any, goal: any, lands: bool);
def shown(taskId: str, toKey: str, old: any, first: any, ghost: any) -> bool;
