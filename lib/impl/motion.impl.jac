impl still -> bool {
    w: any = window;
    return bool(w.matchMedia("(prefers-reduced-motion: reduce)").matches);
}

impl token(name: str, fallback: str) -> str {
    w: any = window;
    v = str(w.getComputedStyle(document.documentElement).getPropertyValue(name)).strip();
    return v or fallback;
}

impl moveTime -> float {
    w: any = window;
    v = token("--motion-move", "260ms");
    n = float(w.parseFloat(v));
    return n if v.endswith("ms") else n * 1000.0;
}

impl roomFoot -> float {
    w: any = window;
    hit: any = document.elementFromPoint(w.innerWidth / 2, w.innerHeight - 2);
    bar: any = hit.closest("nav") if hit else None;
    if bar and w.getComputedStyle(bar).position == "fixed" {
        return float(bar.getBoundingClientRect().top);
    }
    return float(w.innerHeight);
}

impl flashOn(el: any) {
    if el and el.getClientRects().length > 0 {
        el.removeAttribute("data-flash");
        el.getBoundingClientRect();
        el.setAttribute("data-flash", "true");
        el.addEventListener(
            "animationend", lambda { el.removeAttribute("data-flash"); }, {"once": True}
        );
    }
}

impl flash(key: str) {
    flashOn(document.querySelector('[data-line-step="' + key + '"]'));
    flashOn(document.querySelector('[data-strip-step="' + key + '"]'));
}

impl copyOf(row: any) -> any {
    w: any = window;
    ghost: any = row.cloneNode(True);
    cells: any = row.querySelectorAll("[data-col]");
    copies: any = ghost.querySelectorAll("[data-col]");
    for i in range(int(cells.length)) {
        if w.getComputedStyle(cells[i]).display == "none" {
            copies[i].style.display = "none";
        }
    }
    for held in ghost.querySelectorAll("[data-task-open]") {
        held.removeAttribute("data-task-open");
    }
    ghost.removeAttribute("data-task-row");
    ghost.removeAttribute("draggable");
    ghost.setAttribute("data-row-ghost", "true");
    ghost.setAttribute("aria-hidden", "true");
    ghost.setAttribute("inert", "");
    return ghost;
}

impl fly(el: any, frames: list[any], ease: str, after: any) {
    el.setAttribute("data-travel", "true");
    run: any = el.animate(frames, {"duration": moveTime(), "easing": ease});
    end: any = lambda {
        el.removeAttribute("data-travel");
        if after {
            after();
        }
    };
    run.addEventListener("finish", end);
    run.addEventListener("cancel", end);
}

impl slideOut(ghost: any, first: any, goal: any, lands: bool) {
    host: any = document.querySelector(".board-rows");
    far = float(goal.top - first.top);
    dy = far if lands else (SLIDE_PX if far > 0 else 0 - SLIDE_PX);
    ghost.style.cssText = (
        "position:fixed;left:0;top:0;margin:0;pointer-events:none;width:"
        + str(first.width)
        + "px;height:"
        + str(first.height)
        + "px"
    );
    host.appendChild(ghost);
    at: any = ghost.getBoundingClientRect();
    ghost.style.left = str(first.left - at.left) + "px";
    ghost.style.top = str(first.top - at.top) + "px";
    fly(
        ghost,
        [
            {"transform": "none", "opacity": 1},
            {"transform": "translate(0px, " + str(dy) + "px)", "opacity": 0},
        ],
        token("--ease-accelerate", "ease-in"),
        lambda { ghost.remove(); },
    );
}

impl shown(taskId: str, toKey: str, old: any, first: any, ghost: any) -> bool {
    w: any = window;
    now: any = document.querySelector('[data-task-row="' + taskId + '"]');
    group: any = document.querySelector('[data-step="' + toKey + '"]');
    last: any = now.getBoundingClientRect() if now else None;
    if now and now.isSameNode(old) {
        if Math.abs(last.top - first.top) < 1 and Math.abs(last.left - first.left) < 1 {
            return False;
        }
    }
    top = float(w.parseFloat(w.getComputedStyle(group).scrollMarginTop)) if group else 0.0;
    foot = roomFoot();
    if now and last.bottom > top and last.top < foot {
        dx = float(first.left - last.left);
        dy = float(first.top - last.top);
        fly(
            now,
            [
                {"transform": "translate(" + str(dx) + "px, " + str(dy) + "px)"},
                {"transform": "none"},
            ],
            token("--ease-spring", SPRING),
            None,
        );
        return True;
    }
    goal: any = last if now else (group.getBoundingClientRect() if group else None);
    if goal and first.bottom > top and first.top < foot {
        slideOut(ghost, first, goal, not now and goal.top >= top and goal.top < foot);
    }
    flash(toKey);
    return True;
}

impl travel(taskId: str, toKey: str) {
    w: any = window;
    row: any = document.querySelector('[data-task-row="' + taskId + '"]');
    host: any = document.querySelector(".board-rows");
    if not row or not host or not w.MutationObserver or still() {
        return;
    }
    first: any = row.getBoundingClientRect();
    ghost: any = copyOf(row);
    watch: any = None;
    timer: any = 0;
    check: any = lambda {
        if shown(taskId, toKey, row, first, ghost) {
            watch.disconnect();
            w.clearTimeout(timer);
        }
    };
    watch = new(w.MutationObserver, check);
    watch.observe(host, {"childList": True, "subtree": True});
    timer = w.setTimeout(lambda { watch.disconnect(); }, WATCH_MS);
}
