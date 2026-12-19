# agent

flowline - an agent's canvas (/agent?id=): the agent's own settings as six
nodes (#198), a panel for the picked node, and one Save. Brief, ACP agent and
Allowed are the fields the edit sheet has; When, Ask and Result are read only.
Stateful shell: data here, parts under components/agents/canvas.

Implementations for an agent's canvas.

## AgentPage.load

A failed read shows the failure panel with a retry, and an agent missing
from the list is gone, a panel of its own that points at the Agents page.
Neither leaves the skeleton up.

## AgentPage.adopt

The draft and `base` both start from the agent as loaded, through a local:
read straight after its write, `base` is still the value last shown.

## AgentPage.save

Settings first, through `saveAgentEdits` (only what this page changed, over
the agent as the server holds it now), then the nodes' places through
`SaveAgentCanvas`, each only when it changed. A refused setting stops the save
before the places.
