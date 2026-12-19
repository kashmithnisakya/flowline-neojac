impl NodeHeader(
    title: str,
    fixed: bool,
    x: float,
    y: float,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement {
    has dragging: bool = False,
        offX: float = 0.0,
        offY: float = 0.0;

    def down(e: any) {
        e.preventDefault();
        e.currentTarget.setPointerCapture(e.pointerId);
        box = e.currentTarget.closest("[data-canvas]").getBoundingClientRect();
        offX = float(e.clientX) - float(box.left) - x;
        offY = float(e.clientY) - float(box.top) - y;
        dragging = True;
        launch(onSelect());
    }

    def move(e: any) {
        if not dragging {
            return;
        }
        box = e.currentTarget.closest("[data-canvas]").getBoundingClientRect();
        nx = float(e.clientX) - float(box.left) - offX;
        ny = float(e.clientY) - float(box.top) - offY;
        launch(onMove(min(max(nx, 0.0), CANVAS_W - NODE_W), min(max(ny, 0.0), CANVAS_H - NODE_H)));
    }

    def up(e: any) {
        if dragging {
            dragging = False;
            launch(onDropped());
        }
    }

    return <div
        className="flex cursor-grab touch-none items-center justify-between gap-2 border-b px-3 py-1.5 text-meta text-muted-foreground active:cursor-grabbing"
        onPointerDown={down}
        onPointerMove={move}
        onPointerUp={up}
        onPointerCancel={up}
    >
        <span className="font-medium text-foreground">{title}</span>
        {
            if fixed {
                <span key="fixed">Read only</span>
            }
        }
    </div>;
}
