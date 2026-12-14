"""A task Ask has proposed, drawn dashed in the step it would land in until it is applied or dismissed."""

def:pub ProposalRow(
    title: str, assignee: str, due: str, moving: bool, onOpenAsk: Callable[[], any]
) -> JsxElement;
