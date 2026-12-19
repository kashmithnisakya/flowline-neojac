impl CanvasNode(
    item: dict[str, any],
    title: str,
    text: str,
    fixed: bool,
    selected: bool,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement {
    picked = " border-text-secondary bg-bg-selected" if selected else " bg-card";
    return <div
        data-node={item["id"]}
        data-fixed={"true" if fixed else "false"}
        tabIndex={0}
        aria-label={title + ": " + text}
        className={"absolute h-[84px] w-[190px] overflow-hidden rounded-md border text-card-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring" + picked}
        style={{"left": str(item["x"]) + "px", "top": str(item["y"]) + "px"}}
        onClick={lambda { onSelect() }}
        onKeyDown={lambda (e: any) {
            if e.key == "Enter" or e.key == " " {
                e.preventDefault();
                onSelect();
            }
        }}
    >
        <NodeHeader
            title={title}
            fixed={fixed}
            x={float(item["x"])}
            y={float(item["y"])}
            onSelect={onSelect}
            onMove={onMove}
            onDropped={onDropped}
        />
        <div className="px-3 py-2 text-ui"><p className="line-clamp-2 break-words">{text}</p></div>
    </div>;
}
