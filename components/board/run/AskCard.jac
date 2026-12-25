"""A coding run's open ask in its card: what the agent would do, and the agent's own options as buttons."""

import from "react" { useEffect }

def:pub AskCard(run: AgentRunView, onAnswered: Callable[[], any] = None) -> JsxElement;
