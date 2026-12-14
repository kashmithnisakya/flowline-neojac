"""One row of the Overview's worklist, linking to its task: status icon, title, a muted line, an avatar and the time."""

import from "@jac/runtime" { Link }

def:pub NeedsRow(row: dict[str, any]) -> JsxElement;
