"""The setup card's parts: its title block, a field with its hint or error, and the save
error."""

def:pub StepTitle(title: str, sub: str = "") -> JsxElement;

def:pub SetupField(
    id: str,
    label: str,
    value: str,
    placeholder: str,
    hint: str,
    error: str,
    onChange: Callable[[str], any],
    autoComplete: str = "off",
    first: bool = False,
    mono: bool = False,
) -> JsxElement;

def FieldError(id: str, message: str) -> JsxElement;

def:pub SaveError(message: str) -> JsxElement;
