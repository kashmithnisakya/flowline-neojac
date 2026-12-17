# canvas

Canvas helpers: what a node shows, how a connection is drawn and what a flow
needs before an agent can run it. Pure data, nothing from the browser.

## cfgText

One of a node's own settings, or "" when it has none by that name. Each kind
carries its own keys only (a condition has no `who`) and the server drops an
unknown tool, so a setting is read here and never as `cfg["tool"]`, which
raises for a missing key.

## nodeText

The one line a node carries.

## edgePath

A smooth line from one node's right edge to another's left.

## flowProblems

What stops this flow from running, in words. Empty means it is ready.

## drawnOf

The server keeps a canvas as typed nodes and edges (`kind`, `src`, `dst`);
the designer draws with dicts keyed `type`, `from` and `to`. These two
convert at the page's edge, so nothing else in the designer changes.

