"""The switch for the workspace's AI responsibilities: turning it on asks first, turning it off is immediate."""

import from "sonner" { toast }

def:pub AiSwitch(
    enabled: bool, enabledAt: str, loading: bool, onChanged: Callable[[], any]
) -> JsxElement;
