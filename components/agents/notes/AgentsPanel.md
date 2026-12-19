# AgentsPanel

The Agents tab: every agent and the create and edit dialog. It loads its own
lists (agents, roles, steps, projects, model keys) and reloads them after a write.

Create agent is drawn once. With no agent yet it is the empty state's, and the
toolbar's comes with the first agent, so a view never holds two primary buttons
(#92). The toolbar's row keeps its height either way, so the list does not move.

Implementations for the Agents tab.

## AgentsPanel.save

The reply carries the agent as a dict. `decode` makes the view of it before
its name or id is read: read off the dict, either one raises, which showed as
a failed save of an agent the server had kept.

## AgentsPanel.makeHandlers

The dialog's one bag of callbacks, so the panel's body stays a layout.

## AgentsPanel.flip

The draft's list with `id` added or taken out.

## AgentsPanel.makeForEveryRole

One agent per role that has none, each starting from that role's usual
responsibilities, left off until a model is chosen.

## AgentsPanel.change

The one way the draft changes: what a coding agent needs is settled with it,
and the last refusal goes, since it was about the draft before.

## AgentsPanel.showRefusal

The server's reason, on the step it is about. One that belongs to no step
(too many agents, an agent that is gone) stays on the step that sent it.

## AgentsPanel.returnFocus

The dialog has no trigger of its own, so on close the focus would fall to the
page: it goes back to the button that opened it.
