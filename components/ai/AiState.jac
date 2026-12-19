"""The AI page's state card: whether AI is on, what that means, and the switch that changes it."""

glob NOTE_OFF: str = ("While it is off, a task landing on a step queues no run for a "
         "responsibility or an agent, so no new run reaches a model. Ask is separate: it answers "
         "whenever you use it."),
     NOTE_ON: str = ("A role's responsibilities and your agents run when a task lands on their "
         "step. Turning it off queues nothing new and keeps every setting.");

def:pub AiState(
    enabled: bool, enabledAt: str, known: bool, loading: bool, onChanged: Callable[[], any]
) -> JsxElement;
