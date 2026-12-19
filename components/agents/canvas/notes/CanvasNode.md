# CanvasNode

One node on an agent's canvas: one of the agent's settings in a line. Drag it
by its header; a click, Enter or Space picks it for the inspector. The node is
a plain card: only the arrows between nodes are dashed teal, since the chain is
the agent's work.

Every node is NODE_H tall, its text clamped to two lines, because the arrows
are drawn to the edges that height gives. A picked node is a neutral border and
the selected wash; the accent ring is for keyboard focus only.
