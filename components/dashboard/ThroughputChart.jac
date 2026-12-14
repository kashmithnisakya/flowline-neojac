"""Done per week across every project over the last eight weeks, with its loading, failed and empty states."""

def:pub ThroughputChart(
    labels: list[str],
    finished: list[int],
    added: list[int],
    pending: bool = False,
    failed: bool = False,
    onRetry: any = None,
) -> JsxElement;
