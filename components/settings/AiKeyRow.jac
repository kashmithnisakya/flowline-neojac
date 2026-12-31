"""The Agents page's row for one maker's key: who runs on it, its last four, and Change,
which holds the test and removal."""

import from "sonner" { toast }

def agentOf(provider: ProviderView) -> str;
def usedBy(provider: ProviderView) -> str;

def:pub AiKeyRow(
    provider: ProviderView,
    others: int,
    main: bool,
    secretsReady: bool,
    sandbox: bool,
    started: bool,
    onChanged: Callable[[], any],
    opened: bool = False,
) -> JsxElement;
