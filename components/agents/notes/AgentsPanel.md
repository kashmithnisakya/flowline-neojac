# AgentsPanel

The Agents tab: every agent and the create and edit dialog. It loads its own
lists (agents, roles, steps, projects, model keys) and reloads them after a write.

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
