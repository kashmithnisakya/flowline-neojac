# AgentsPanel

The Agents tab: the role agents, the picked one's card, the older agents and
the edit sheet. It loads the workspace (steps, repositories), the agents and
the key together, and reloads the agents after a write.

A switch refused for want of the key shows KeyNeeded, which goes to the Key
tab; any other refusal is a toast.

## AgentsPanel.save

The reply carries the agent as a dict. `decode` makes the view of it before
its name is read: read off the dict, it raises, which showed as a failed save
of an agent the server had kept.
