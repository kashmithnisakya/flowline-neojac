"""An ask's body in a well: a diff's lines beside a sign column, or a command whole, scrolling inside itself."""

obj DiffLine {
    has n: int,
        sign: str,
        text: str,
        kind: str;
}

def diffLines(body: str) -> list[DiffLine];

def:pub AskDiff(body: str) -> JsxElement;
