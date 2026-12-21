# AiState

The bar over both views of the Agents page (#222): what the agents run on, the key
they use, and the AI switch (`AiSwitch`) on its trailing edge, as a Settings row
(R5). The same switch is in Settings › AI, where the key is saved.

"Your agents run on Claude" is said only when they can: AI is on, a key is saved and
the server has a sandbox host (`running`). Otherwise it is "AI is on" or "AI is off".
The two sentences are near one length, so the switch stays put as it is flipped.

The words are only what the server does. The switch gates what queues (the
agents on a step, `queue_agents`) and a retry; a run queued before it was turned
off still runs, and the chat never reads it. So the bar never says that nothing
leaves the server.

While the first load is out the page hands in the state this browser last saw
(`known`); with none, the title and the words are skeletons.
