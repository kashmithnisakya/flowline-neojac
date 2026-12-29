"""A board row under each filter facet: the Due choices, what a row counts as, and
facets typed into the search."""

glob DUE_CHOICES: list[list[str]] = [
         ["overdue", "Overdue"],
         ["week", "This week"],
         ["none", "No date"],
     ],
     TYPED_KEYS: dict[str, str] = {
         "role": "role",
         "priority": "priority",
         "due": "due",
         "category": "category",
         "tag": "tag",
         "estimate": "estimate",
     },
     DUE_WORDS: list[list[str]] = [
         ["overdue", "overdue"],
         ["late", "overdue"],
         ["week", "week"],
         ["this-week", "week"],
         ["today", "today"],
         ["none", "none"],
         ["no-date", "none"],
     ];

def begins(word: str, said: str) -> bool;
def typedOne(t: TaskRow, key: str, said: str, today: str, role: str) -> bool;
def:pub dueIs(t: TaskRow, due: str, today: str) -> bool;
def:pub rowHas(t: TaskRow, key: str, value: str, today: str, role: str = "") -> bool;
def:pub readQuery(query: str) -> dict[str, any];
def:pub typedHit(
    t: TaskRow, typed: list[list[str]], today: str, role: str = ""
) -> bool;
