"""One turn of the chat: the person's message, then the agent's words, its steps folded, and why it stopped short."""

def foldSteps(moments: list[RunMoment]) -> list[list[RunMoment]];
def stepsLabel(count: int) -> str;

def:pub ChatTurnView(turn: ChatTurn, live: bool) -> JsxElement;
