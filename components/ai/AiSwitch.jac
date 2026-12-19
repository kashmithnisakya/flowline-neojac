"""The switch for the workspace's AI: turning it on asks first, turning it off is immediate."""

import from "sonner" { toast }

def:pub AiSwitch(
    enabled: bool, loading: bool, describedBy: str, onChanged: Callable[[], any]
) -> JsxElement;
