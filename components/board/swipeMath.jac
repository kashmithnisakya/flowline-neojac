"""How a board row answers touch below lg: the widths it slides, how far a swipe must go, and how long a press is."""

glob:pub ACT_W: float = 72.0,
         LONG_MS: int = 480,
         SLOP: float = 8.0;

def:pub onPhone -> bool;

def:pub slideTo(start: float, moved: float, width: float) -> float;

def:pub restAt(dx: float, width: float) -> float;
