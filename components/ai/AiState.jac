"""The bar over the Agents page: what the agents run on, the key they use, and the switch for AI."""

glob NOTE_OFF: str = ("While it is off no agent runs. On, an agent reads its task's repository and "
         "changes no file."),
     NOTE_ON: str = ("An agent that is on reads its task's repository when the task lands on its "
         "step. It changes no file.");

def:pub AiState(
    enabled: bool,
    enabledAt: str,
    known: bool,
    loading: bool,
    running: bool,
    keyLast: str,
    onAddKey: Callable[[], any],
    onChanged: Callable[[], any],
) -> JsxElement;
