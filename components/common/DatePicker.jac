"""A month-grid date picker in place of the native input, whose trigger shows the date the way a person says it."""

glob MONTHS: list[str] = [
         "January",
         "February",
         "March",
         "April",
         "May",
         "June",
         "July",
         "August",
         "September",
         "October",
         "November",
         "December",
     ],
     WEEKDAYS: list[str] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];

def pad2(n: int) -> str;

def isoOf(year: int, month: int, day: int) -> str;
def daysIn(year: int, month: int) -> int;
def firstOffset(year: int, month: int) -> int;

def prettyLabel(iso: str) -> str;

def todayIso -> str;

def:pub DatePicker(
    value: str,
    onChange: Callable[[str], any],
    clearable: bool = False,
    className: str = "",
    iconOnly: bool = False,
    label: str = "",
    placeholder: str = "Pick a date",
) -> JsxElement;
