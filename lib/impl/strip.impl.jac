impl sidesWithMore(strip: any) -> str {
    sides: list[str] = [];
    if strip {
        if strip.scrollLeft > 1 {
            sides.append("start");
        }
        if strip.scrollWidth - strip.clientWidth - strip.scrollLeft > 1 {
            sides.append("end");
        }
    }
    return " ".join(sides);
}

impl markSides(strip: any) {
    if strip {
        said = sidesWithMore(strip);
        if strip.getAttribute("data-more") != said {
            strip.setAttribute("data-more", said);
        }
    }
}

impl watchStrip(strip: any, keep: str = "") -> any {
    w: any = window;
    watch: any = None;
    onMove: any = lambda { markSides(strip); };
    onSize: any = lambda {
        markSides(strip);
        if keep {
            showItem(strip, strip.querySelector(keep), False);
        }
    };
    onFocus: any = lambda (e: any) {
        if e.target.matches(":focus-visible") {
            showItem(strip, e.target, False);
        }
    };
    if strip {
        strip.addEventListener("scroll", onMove, {"passive": True});
        strip.addEventListener("focusin", onFocus);
        if w.ResizeObserver {
            watch = new(w.ResizeObserver, onSize);
            watch.observe(strip);
            for item in strip.children {
                watch.observe(item);
            }
        }
        markSides(strip);
    }
    return lambda {
        if strip {
            strip.removeEventListener("scroll", onMove);
            strip.removeEventListener("focusin", onFocus);
        }
        if watch {
            watch.disconnect();
        }
    };
}

impl showItem(strip: any, item: any, smooth: bool = True) {
    if strip and item and strip.scrollWidth > strip.clientWidth {
        box: any = strip.getBoundingClientRect();
        at: any = item.getBoundingClientRect();
        if at.left < box.left + STRIP_FADE or at.right > box.right - STRIP_FADE {
            w: any = window;
            calm: bool = w.matchMedia("(prefers-reduced-motion: reduce)").matches;
            strip.scrollTo({
                "left": strip.scrollLeft
                    + at.left
                    - box.left
                    - (box.width - at.width) / 2,
                "behavior": "smooth" if smooth and not calm else "instant",
            });
        }
    }
}
