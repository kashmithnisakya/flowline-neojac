# canvas

An agent's canvas is its own settings drawn as six nodes (#198): When, Brief,
ACP agent, Allowed, Ask and Result, joined in that order. Only where each sits
is the canvas's; what each says comes from the agent. Pure data, nothing from
the browser.

## layoutOf

The six nodes in the chain's order, each where it was saved or at its spot in
the default layout (`NODE_SPOTS`: three across, then back along a second row).

## positionsOf

Where the nodes sit, as the server keeps a canvas. A node carries no setting.

## nodeText

The one line a node carries, from the agent and the page's unsaved draft.

## fixedLines

What the inspector says for a node the canvas shows but does not change: its
line, then why.

## edgePath

A curve between two nodes, along whichever axis they are further apart on: a
row's arrows run sideways (right to left on the second row), the turn between
rows runs down.
