impl FlowLine(
    steps: list[StepView],
    order: list[str],
    selectedId: str = "",
    panX: float = 0.0,
    panY: float = 0.0,
    room: float = 0.0,
    frameW: float = 0.0,
    canvasRef: Ref[any] = None,
    layoutRef: Ref[any] = None,
    viewportRef: Ref[any] = None,
    onSelect: Callable[[str], any] = None,
    onCanvasClick: Callable[[], any] = None,
) -> JsxElement {
    has fontTick: int = 0;
    useEffect(
        lambda -> any {
            w: any = window;
            live_: any = {"on": True};
            if w.document and w.document.fonts {
                w.document.fonts.ready.then(
                    lambda {
                        if live_["on"] {
                            clearMeasure();
                            fontTick = fontTick + 1;
                        }
                    },
                );
            }
            return lambda { live_["on"] = False; };
        },
        [],
    );
    units = lineUnits(steps);
    plan = linePlan(
        steps, order, units["unitW"], units["unitH"], units["labelW"], room
    );
    rects: dict[str, list[float]] = plan["rects"];
    if layoutRef {
        layoutRef.current = {
            "rects": rects,
            "nodes": plan["nodes"],
            "extent": plan["extent"],
            "zoom": 1.0,
        };
    }
    eb: list[float] = plan["extent"];
    more: list[str] = [];
    if frameW > 0.0 and panX + eb[0] < -4.0 {
        more.append("start");
    }
    if frameW > 0.0 and panX + eb[2] > frameW + 4.0 {
        more.append("end");
    }
    drawn = wireLooks(plan["wires"], units["labels"], selectedId);

    return <div
        ref={viewportRef}
        data-canvas="flow"
        data-view="line"
        className="relative h-full w-full touch-none select-none overflow-hidden bg-background cursor-grab active:cursor-grabbing"
        onClick={lambda {
            if onCanvasClick {
                launch(onCanvasClick());
            }
        }}
    >
        <div className="line-fade absolute inset-0" data-more={" ".join(more) or None}>
            <div
                ref={canvasRef}
                className="absolute left-0 top-0 z-10"
                style={{"transform": "translate(" + str(panX) + "px, " + str(panY) + "px)"}}
            >
                <LineWires drawn={drawn} />
                {
                    for s in steps {
                        <Station
                            key={s.id}
                            step={s}
                            rect={rects[s.id]}
                            selected={selectedId == s.id}
                            onSelect={onSelect}
                        />
                    }
                }
            </div>
        </div>
    </div>;
}
