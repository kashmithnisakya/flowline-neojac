impl CanvasEdges(nodes: list[dict[str, any]]) -> JsxElement {
    pairs: list[list[str]] = [];
    for (i, key) in enumerate(AGENT_CANVAS_NODES) {
        if i > 0 {
            pairs.append([AGENT_CANVAS_NODES[i - 1], key]);
        }
    }
    return <svg
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 size-full overflow-visible"
    >
        <defs>
            <marker
                id="agent-arrow"
                viewBox="0 0 10 10"
                refX={9}
                refY={5}
                markerWidth={7}
                markerHeight={7}
                orient="auto"
            ><path d="M0 0 L10 5 L0 10 z" fill="var(--ai)" /></marker>
        </defs>
        {
            for pair in pairs {
                <path
                    key={pair[0]}
                    data-edge={pair[0] + "-" + pair[1]}
                    d={edgePath(findNode(nodes, pair[0]), findNode(nodes, pair[1]))}
                    fill="none"
                    stroke="var(--ai)"
                    strokeWidth={1.6}
                    strokeDasharray="5 4"
                    markerEnd="url(#agent-arrow)"
                />
            }
        }
    </svg>;
}
