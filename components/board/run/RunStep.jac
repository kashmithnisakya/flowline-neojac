"""One line of a coding run: a step with its tool and outcome, a message, the bridge's own note, or a new attempt."""

def stepWord(status: str, live: bool, asking: bool) -> str;

def:pub RunStep(moment: RunMoment, live: bool, asking: bool = False) -> JsxElement;
