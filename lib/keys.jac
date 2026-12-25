"""The app's keys: what each is called on this machine, a control's hint, and the list the Keyboard sheet draws."""

glob:pub KEY_GROUPS: list[list[str]] = [
    ["anywhere", "Anywhere"],
    ["board", "Board"],
    ["flowline", "Flow line"],
    ["palette", "Search"],
];

glob:pub KEY_ROWS: list[list[str]] = [
    ["anywhere", "mod+K", "Search or jump"],
    ["anywhere", "mod+/", "Open or close the chat"],
    ["anywhere", "mod+,", "Open Settings"],
    ["anywhere", "?", "Show this list"],
    ["anywhere", "Esc", "Close what is open"],
    ["board", "N", "New task"],
    ["board", "/", "Search tasks"],
    ["board", "Esc", "Clear the search, from its field"],
    ["board", "Enter", "Open the task in focus"],
    ["board", "M", "Move the task in focus or open"],
    ["board", "1 to 9", "Pick a step in the move menu"],
    ["board", "J", "Next task, with one open"],
    ["board", "K", "Previous task, with one open"],
    ["board", "mod+Enter", "Create the task, in New task"],
    ["board", "← →", "Resize a column, from its edge"],
    ["flowline", "F or 0", "Fit the line to the window"],
    ["flowline", "+ -", "Zoom in and out"],
    ["flowline", "Space", "Hold and drag to pan"],
    ["palette", "↑ ↓", "Move through the list"],
    ["palette", "Enter", "Open the one marked"],
    ["palette", "mod+/", "Ask the chat what you typed"],
];

glob SHOWN: dict[str, str] = {"Enter": "↵"};

glob SPOKEN: dict[str, str] = {
    "/": "Slash",
    ",": "Comma",
    "?": "Question mark",
    "+": "Plus",
    "-": "Minus",
    "←": "Left arrow",
    "→": "Right arrow",
    "↑": "Up arrow",
    "↓": "Down arrow",
    "Esc": "Escape",
};

def:pub modKey -> str;

def:pub keyName(combo: str) -> str;

def:pub keySpoken(combo: str) -> str;

def:pub keyHint(label: str, combo: str) -> str;

def:pub typingIn(target: any) -> bool;

def:pub rowsOf(group: str) -> list[list[str]];

def:pub touchOnly -> bool;
