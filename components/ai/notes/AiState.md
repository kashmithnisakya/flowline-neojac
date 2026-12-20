# AiState

The Agents page's AI row, above both views: the AI mark, "AI is on" or "AI is
off", one sentence of what that means, and the switch (`AiSwitch`) on the row's
trailing edge, as a Settings row (R5). The same switch is in Settings › AI.

The words are only what the server does. The switch gates what queues (the
agents on a step, `queue_agents`) and a retry; a run queued before it was turned
off still runs, and the chat never reads it. So the row never says that nothing
leaves the server.

While the first load is out the page hands in the state this browser last saw
(`known`); with none, the title and the words are skeletons.
