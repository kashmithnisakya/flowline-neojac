# AiState

The AI page's state card, above the tabs on every tab: the AI mark, "AI is on" or
"AI is off", what that means, and the switch (`AiSwitch`). The switch sits on the
title's line so it does not move when the words under it change length.

The words are only what the server does. The switch gates what queues (a role's
responsibilities and agents, `queue_responsibilities`) and a retry; a run queued
before it was turned off still runs, and Ask never reads it. So the card never says
that nothing leaves the server.

While the first load is out the page hands in the state this browser last saw
(`known`); with none, the title and the words are skeletons.
