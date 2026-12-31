"""The Overview's first line: what needs someone now as one sentence, with the late and
blocked parts in danger."""

def joiner(i: int, n: int) -> str;

def:pub headlineParts(
    late: int, blocked: int, review: int, due: int
) -> list[dict[str, any]];

def:pub Headline(parts: list[dict[str, any]], placeholder: bool = False) -> JsxElement;
