impl fitBars(el: any) {
    bars: any = el.querySelectorAll("[data-roadmap-bar]");
    count = int(bars.length);
    for i in range(count) {
        bars[i].removeAttribute("data-fit");
        reset: any = bars[i].querySelector("[data-bar-text]");
        if reset {
            reset.style.maxWidth = "";
        }
    }
    plans: list[list[any]] = [];
    for i in range(count) {
        bar: any = bars[i];
        text: any = bar.querySelector("[data-bar-text]");
        if text and text.scrollWidth > bar.clientWidth {
            cell: any = bar.parentElement;
            inside: any = bar.clientWidth - PAD;
            after: any = cell.clientWidth - bar.offsetLeft - bar.offsetWidth - GAP;
            before: any = bar.offsetLeft - GAP;
            bare: any = text.scrollWidth - PAD;
            side = "after" if after >= bare or after >= before else "before";
            room: any = after if side == "after" else before;
            if room >= bare or room > inside {
                plans.append([bar, text, side, room, bare]);
            }
        }
    }
    for plan in plans {
        plan[0].setAttribute("data-fit", plan[2]);
        if plan[3] < plan[4] {
            plan[1].style.maxWidth = str(plan[3] if plan[3] > 0 else 0) + "px";
        }
    }
}

impl watchBars(el: any) -> any {
    w: any = window;
    watch: any = None;
    if el {
        fitBars(el);
        if w.ResizeObserver {
            watch = new(w.ResizeObserver, lambda { fitBars(el); });
            watch.observe(el);
        }
    }
    return lambda {
        if watch {
            watch.disconnect();
        }
    };
}
