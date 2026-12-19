"""What a board row says about a task as text: the due date in words, the reason line, and whether it is late."""

glob WEEKDAY: list[str] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
def:pub dueWords(iso: str, status: str, today: str) -> str;
def:pub dateFact(t: TaskRow, today: str) -> str;
def leadNote(notes: str, anyLine: bool) -> str;

def:pub isLate(t: TaskRow, today: str) -> bool;
def:pub alertLine(t: TaskRow, today: str) -> str;
