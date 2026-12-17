# agent

flowline - an agent's canvas (/agent?id=): the flow drawn for one agent, with
nodes to move, connect and edit, a panel for the selected node, and a check of
what stops it running. The When node edits the agent's own setup; every other
node is saved with the canvas. Stateful shell: data here, parts under
components/agents/canvas.

Implementations for an agent's canvas.

## AgentPage.load

A failed read shows the failure panel with a retry, and an agent missing
from the list is gone, a panel of its own that points at the AI page.
Neither leaves the skeleton up.

## AgentPage.saveSetup

The When node edits the agent's own setup, so it saves the agent. The reply
carries the agent as a dict, and `decode` makes the view the page draws from;
`saveCanvas` does the same.
