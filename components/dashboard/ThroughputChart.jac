"""The Overview's Throughput card: this week's moves to Done as seven day bars, or a note with nothing to count."""

def:pub ThroughputChart(
    days: list[dict[str, any]], pending: bool = False, note: str = ""
) -> JsxElement;
