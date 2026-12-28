# ChatLog

A new chat opens on what to ask first (R22 of the polish audit): "Ask about
your work", what the chat can do, and three questions it answers, at the foot
of the panel beside the box they fill (#273). The title names no project: a
project called Flowline read as asking about the product.
`SUGGESTIONS` are real prompts, not placeholders (#71); the third stands in for
the Overview's standup button, which #219 removed. A question only fills the
composer (`onSuggest`), as the palette's "Ask the chat" does: sending starts a
sandbox, so the person sends it.

With no Anthropic key (`needsKey`) the questions give way to `ChatKeyNote`: none could be
answered.

The first message waits for a sandbox, about 5 seconds, so the wait says
"Starting the agent" until the agent's session is open and "Answering" after.
Its `key` is the state, so the count starts again when the agent is ready.
