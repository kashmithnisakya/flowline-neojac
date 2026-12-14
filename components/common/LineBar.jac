"""The line bar under a project's header: its steps joined by one line, each with its status icon, name and count."""

def jump(key: str);

def:pub LineBar(
    name: str,
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    ai: list[bool] = [],
) -> JsxElement;
