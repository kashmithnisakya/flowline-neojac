"""The Agents page's AI row: whether AI is on, in one sentence, and the switch on its trailing edge."""

glob NOTE_OFF: str = ("While it is off no agent runs. On, an agent reads its task's repository and "
         "says what it would change, without changing a file."),
     NOTE_ON: str = ("An agent whose switch is on reads its task's repository when the task lands "
         "on its step, and says what it would change without changing a file.");

def:pub AiState(
    enabled: bool, enabledAt: str, known: bool, loading: bool, onChanged: Callable[[], any]
) -> JsxElement;
