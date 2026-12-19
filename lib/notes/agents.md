# agents

Agents on the client: an agent as a draft to save, how a row names its steps
and model, the status the canvas shows and the node graph an agent starts on
its canvas. Pure data, no walker calls and nothing from the browser.

## draftOf

A saved agent as an editable draft, without a tool that no longer exists
(toolKind answers "" for one). Its duties go back as they are, since SaveAgent
refuses a role agent's changed duties.

## offeredTools

The tools the pages offer: every one but those that need a sandbox, unless this
server has a sandbox host.

## covers

Does this access cover tools of this kind?

## whenText

When an agent wakes, in words.

## modelShort

A model as the one word a row shows: haiku, sonnet or opus.

## stepsText

The names of the steps an agent wakes on, in the flow line's order.

## statusOf

[label, tone] for a row: what an agent needs, or whether it is on.

## startCanvas

The graph an agent starts on its canvas: when, what it reads, the prompt,
an approval when it only suggests, then what it does.
