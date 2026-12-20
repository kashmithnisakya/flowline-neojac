impl AgentCanvas(
    agent: AgentView,
    draft: dict[str, any],
    nodes: list[dict[str, any]],
    steps: list[StepView],
    repos: list[RepoView],
    sel: str,
    onSelect: Callable[[str], any],
    onMove: Callable[[str, float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement {
    return <div
        className="relative h-full min-h-[470px] overflow-auto rounded-md border bg-card"
        style={{"backgroundImage": "radial-gradient(var(--border-strong) 1px, transparent 1px)", "backgroundSize": "20px 20px"}}
    >
        <div
            data-canvas="agent"
            className="relative"
            style={{"width": str(CANVAS_W) + "px", "height": str(CANVAS_H) + "px"}}
        >
            <CanvasEdges nodes={nodes} />
            {
                for n in nodes {
                    <CanvasNode
                        key={n["id"]}
                        item={n}
                        title={NODE_TITLES[n["id"]]}
                        text={nodeText(n["id"], agent, draft, steps, repos)}
                        fixed={n["id"] in FIXED_NODES}
                        selected={sel == n["id"]}
                        onSelect={lambda { onSelect(n["id"]) }}
                        onMove={lambda (x: float, y: float) { onMove(n["id"], x, y) }}
                        onDropped={onDropped}
                    />
                }
            }
        </div>
    </div>;
}
