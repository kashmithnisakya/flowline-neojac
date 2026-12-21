"""Settings › AI's key row: the key's last four, and Change, which opens the field, the test and the removal."""

import from "sonner" { toast }

def:pub AiKeyRow(
    provider: ProviderView,
    secretsReady: bool,
    sandbox: bool,
    started: bool,
    onChanged: Callable[[], any],
) -> JsxElement;
