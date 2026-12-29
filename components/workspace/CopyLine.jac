"""A value shown with a button that copies it: the MCP address, a new token, a
command."""

import from "sonner" { toast }

def:pub CopyLine(
    value: str, label: str, said: str = "Copied", wrap: bool = False
) -> JsxElement;
