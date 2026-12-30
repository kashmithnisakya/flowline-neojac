# AiKeyRow

One row a maker, whether or not it has a key. The key is never reported: the row shows its
last four only (`key_last`). An OpenAI key saved before #195 counts as none and is asked
for again: it was given for reviews.

The hint says who runs on it (`usedBy`), since that is what removing it stops: the chat
counts, and `others` is how many roles go on with another key.

The main agent's first key starts the agents (`StartAgents`), so its button says so and what
the key means is said over the field. On a server with no sandbox host, where nothing can
start, the key is only kept (`SaveProviderKey`), as one that replaces another is. A key
just saved is asked about once, so one the provider refuses says so here.

`opened` starts it with the field open: every Add key button lands here (`openAgentKey`).
