"""The sign-in form's small line glyphs: the expired clock, the password's eye and the
length rule's mark."""

def Glyph(
    size: int, weight: float, className: str = "", children: any = None
) -> JsxElement;

def:pub ClockGlyph -> JsxElement;

def:pub EyeGlyph(crossed: bool) -> JsxElement;

def:pub RuleGlyph(met: bool) -> JsxElement;
