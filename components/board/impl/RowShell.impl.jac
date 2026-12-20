impl RowShell(
    taskId: str,
    className: str,
    onOpen: Callable[[], any],
    onMoveKey: Callable[[], any],
    onDropBeside: Callable[[str, str, bool], any],
    children: any = None,
    onDone: Callable[[], any] | None = None,
) -> JsxElement {
    has dragging: bool = False,
        hint: str = "",
        dx: float = 0.0,
        sliding: bool = False,
        touchRef: Ref[any] = Ref(None),
        eatRef: Ref[bool] = Ref(False);

    acts = ACT_W * (2.0 if onDone else 1.0);

    def touchDown(e: any) {
        if e.pointerType != "touch" or not onPhone() {
            return;
        }
        held: dict[str, any] = {
            "x": float(e.clientX),
            "y": float(e.clientY),
            "mode": "",
            "base": dx,
        };
        held["timer"] = window.setTimeout(
            lambda {
                if held["mode"] == "" {
                    held["mode"] = "press";
                    eatRef.current = True;
                    dx = 0.0;
                    launch(onMoveKey());
                }
            },
            LONG_MS,
        );
        touchRef.current = held;
    }

    def touchMove(e: any) {
        held: any = touchRef.current;
        if not held {
            return;
        }
        mx = float(e.clientX) - held["x"];
        my = float(e.clientY) - held["y"];
        if held["mode"] == "" and (Math.abs(mx) > SLOP or Math.abs(my) > SLOP) {
            window.clearTimeout(held["timer"]);
            held["mode"] = "x" if Math.abs(mx) > Math.abs(my) else "y";
            if held["mode"] == "x" {
                e.currentTarget.setPointerCapture(e.pointerId);
                sliding = True;
            }
        }
        if held["mode"] == "x" {
            dx = slideTo(held["base"], mx, acts);
        }
    }

    def touchUp(e: any) {
        held: any = touchRef.current;
        touchRef.current = None;
        if held {
            window.clearTimeout(held["timer"]);
            if held["mode"] == "x" {
                eatRef.current = True;
                sliding = False;
                dx = restAt(dx, acts);
            }
        }
    }

    def act(run: Callable[[], any]) {
        dx = 0.0;
        launch(run());
    }

    def half(e: DragEvent) -> str {
        r = e.currentTarget.getBoundingClientRect();
        return "above" if (e.clientY - r.top) < r.height / 2.0 else "below";
    }

    def start(e: DragEvent) {
        dt = e.dataTransfer;
        if dt {
            dt.setData(DRAG_TYPE, taskId);
            dt.effectAllowed = "move";
        }
        dragging = True;
    }

    def over(e: DragEvent) {
        if not dragging {
            e.preventDefault();
            e.stopPropagation();
            hint = half(e);
        }
    }

    def drop(e: DragEvent) {
        e.preventDefault();
        e.stopPropagation();
        hint = "";
        dt = e.dataTransfer;
        dragged = dt.getData(DRAG_TYPE) if dt else "";
        if dragged and dragged != taskId {
            launch(onDropBeside(dragged, taskId, half(e) == "above"));
        }
    }

    def click(e: MouseEvent) {
        if eatRef.current or dx < 0.0 {
            eatRef.current = False;
            dx = 0.0;
            return;
        }
        title: any = e.currentTarget.querySelector("[data-task-open]");
        if title {
            title.focus({"preventScroll": True});
        }
        launch(onOpen());
    }

    def key(e: KeyboardEvent) {
        k = str(e.key);
        if (k == "m" or k == "M") and not (e.metaKey or e.ctrlKey or e.altKey) {
            e.preventDefault();
            launch(onMoveKey());
        }
    }

    return <li
        data-task-row={taskId}
        data-swiping={"true" if sliding else None}
        draggable={not onPhone()}
        onPointerDown={touchDown}
        onPointerMove={touchMove}
        onPointerUp={touchUp}
        onPointerCancel={touchUp}
        onContextMenu={lambda (e: any) {
            if touchRef.current or eatRef.current {
                e.preventDefault();
            }
        }}
        style={{"--swipe-x": str(dx) + "px"}}
        onDragStart={start}
        onDragEnd={lambda { dragging = False; }}
        onDragOver={over}
        onDragLeave={lambda { hint = ""; }}
        onDrop={drop}
        onClick={click}
        onKeyDown={key}
        className={className + (" opacity-50" if dragging else "") + (" overflow-hidden" if dx < 0.0 else "")}
    >
        {
            if hint {
                <span
                    key="hint"
                    className={"pointer-events-none absolute inset-x-3 h-0.5 rounded-full bg-primary " + ("-top-px" if hint == "above" else "-bottom-px")}
                />
            }
        }
        {
            if dx < 0.0 {
                <RowSwipe
                    key="acts"
                    width={-dx}
                    onMove={lambda { act(onMoveKey); }}
                    onDone={(lambda { act(onDone); }) if onDone else None}
                />
            }
        }
        {children}
    </li>;
}
