impl still -> bool {
    w: any = window;
    return bool(w.matchMedia("(prefers-reduced-motion: reduce)").matches);
}

impl token(name: str, fallback: str) -> str {
    w: any = window;
    v = str(
        w.getComputedStyle(document.documentElement).getPropertyValue(name)
    ).strip();
    return v or fallback;
}

impl msOf(name: str, fallback: str) -> float {
    w: any = window;
    v = token(name, fallback);
    n = float(w.parseFloat(v));
    return n if v.endswith("ms") else n * 1000.0;
}

impl moveTime -> float {
    return msOf("--motion-move", "260ms");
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
    top = float(w.parseFloat(w.getComputedStyle(group).scrollMarginTop))
        if group
        else 0.0;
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

impl lineOf(look: any) -> float {
    w: any = window;
    tall = float(w.parseFloat(look.lineHeight));
    return tall if tall > 0 else float(w.parseFloat(look.fontSize)) * 1.25;
}

impl titleCopy(src: any, look: any, first: any) -> any {
    ghost: any = document.createElement("div");
    ghost.textContent = str(src.textContent);
    ghost.setAttribute("data-title-flight", "true");
    ghost.setAttribute("aria-hidden", "true");
    top = float(first.top) + (float(first.height) - lineOf(look)) / 2.0;
    ghost.style.cssText = (
        "position:fixed;margin:0;padding:0;pointer-events:none;z-index:100;"
        + "white-space:nowrap;overflow:hidden;text-overflow:ellipsis;transform-origin:0 "
            "0;"
        + "left:"
        + str(first.left)
        + "px;top:"
        + str(top)
        + "px;width:"
        + str(first.width)
        + "px;font-family:"
        + str(look.fontFamily)
        + ";font-size:"
        + str(look.fontSize)
        + ";font-weight:"
        + str(look.fontWeight)
        + ";line-height:"
        + str(lineOf(look))
        + "px;letter-spacing:"
        + str(look.letterSpacing)
        + ";color:"
        + str(look.color)
    );
    return ghost;
}

impl landTitle(ghost: any, field: any, first: any, look: any) {
    w: any = window;
    sheet: any = field.closest("[data-task-sheet]");
    box: any = field.getBoundingClientRect();
    to: any = w.getComputedStyle(field);
    dx = 0.0;
    if sheet {
        dx = float(sheet.getBoundingClientRect().left) - float(sheet.offsetLeft);
    }
    scale = float(w.parseFloat(to.fontSize)) / float(w.parseFloat(look.fontSize));
    padLeft = float(w.parseFloat(to.paddingLeft));
    padTop = float(w.parseFloat(to.paddingTop));
    room = (float(box.width) - padLeft - float(w.parseFloat(to.paddingRight))) / scale;
    top = float(first.top) + (float(first.height) - lineOf(look)) / 2.0;
    goLeft = float(box.left) - dx + padLeft - float(first.left);
    goTop = float(box.top) + padTop + (lineOf(to) - lineOf(look) * scale) / 2.0 - top;
    document.body.appendChild(ghost);
    wide = float(ghost.scrollWidth);
    last = wide if wide < room else room;
    time = msOf("--motion-sheet", "200ms");
    ease = token("--ease-sheet", SHEET_EASE);
    run: any = ghost.animate(
        [
            {
                "transform": "none",
                "width": str(first.width) + "px",
                "opacity": 1,
                "easing": ease,
            },
            {"opacity": 1, "offset": 0.75},
            {
                "transform": "translate("
                    + str(goLeft)
                    + "px, "
                    + str(goTop)
                    + "px) scale("
                    + str(scale)
                    + ")",
                "width": str(last) + "px",
                "opacity": 0,
            },
        ],
        {"duration": time, "fill": "forwards"},
    );
    field.animate(
        [{"opacity": 0}, {"opacity": 0, "offset": 0.75}, {"opacity": 1}],
        {"duration": time},
    );
    gone: any = lambda { ghost.remove(); };
    run.addEventListener("finish", gone);
    run.addEventListener("cancel", gone);
}

impl flyTitle(taskId: str) {
    w: any = window;
    src: any = document.querySelector(
        '[data-task-row="' + taskId + '"] [data-task-open]'
    );
    if not src or still() {
        return;
    }
    first: any = src.getBoundingClientRect();
    if first.width < 1 or first.bottom < 0 or first.top > w.innerHeight {
        return;
    }
    look: any = w.getComputedStyle(src);
    ghost: any = titleCopy(src, look, first);
    words = str(src.textContent).strip();
    until = float(Date.now()) + float(WATCH_MS);
    seek: any = None;
    seek = lambda {
        field: any = document.querySelector("[data-task-sheet] [data-task-title]");
        if field and str(field.value).strip() == words {
            landTitle(ghost, field, first, look);
        } elif float(Date.now()) < until {
            w.requestAnimationFrame(seek);
        }
    };
    w.requestAnimationFrame(seek);
}
