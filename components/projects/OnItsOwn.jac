"""A project's "Runs on its own" switch, saved the moment it is flipped."""

import from "sonner" { toast }

def:pub OnItsOwn(
    projectId: str, on: bool, onChanged: Callable[[], any] = None
) -> JsxElement;
