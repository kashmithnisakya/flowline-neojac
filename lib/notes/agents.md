# agents

Agents on the client: an agent as a draft to save, how a row names its steps
and model, the status the canvas shows, and the one save the Agents page and
the canvas share. Only `saveAgentEdits` calls a walker.

## draftOf

A saved agent as an editable draft, without a tool that no longer exists
(toolKind answers "" for one). Its duties go back as they are, since SaveAgent
refuses a role agent's changed duties.

## whenText

When an agent wakes, in words.

## modelShort

A model as a person names it: `anthropic:claude-sonnet-5-5` is "Sonnet 5.5"
(R5). A date in the identifier is dropped; an unknown name is shown as it is.

## stepsText

The names of the steps an agent wakes on, in the flow line's order.

## statusOf

[label, tone] for a row: what an agent needs, or whether it is on.

## modelOptions

The models the edit sheet and the canvas offer: every model of every provider,
by its one word.

## editsOver

What to send `SaveAgent`: the agent as the server holds it now, with only the
fields this page changed since it loaded (`AGENT_EDITS`, against `base`).
`SaveAgent` overwrites what it is sent, so a page that saved second used to undo
the other's change (#198). Commands compare as joined text, not as lists.

## saveAgentEdits

Reads the agent again, sends `editsOver`, and answers `ok`, `message` and the
saved `agent`. The Agents page's sheet and the canvas both save through it.
