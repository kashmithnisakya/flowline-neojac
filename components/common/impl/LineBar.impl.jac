impl jump(key: str) -> bool {
    el: any = document.querySelector('[data-step="' + key + '"]');
    if el {
        el.scrollIntoView({"behavior": "smooth", "block": "start"});
    }
    return bool(el);
}

impl stepInView(keys: list[str]) -> str {
    w: any = window;
    page: any = document.documentElement;
    found: list[str] = [];
    tops: list[float] = [];
    margin = 0.0;
    for key in keys {
        el: any = document.querySelector('[data-step="' + key + '"]');
        if el {
            found.append(key);
            tops.append(el.getBoundingClientRect().top);
            margin = w.parseFloat(w.getComputedStyle(el).scrollMarginTop);
        }
    }
    foot = page.scrollHeight - w.innerHeight - 1;
    start = 0.0;
    for y in tops {
        land = y + w.scrollY - margin;
        if land < foot and land > start {
            start = land;
        }
    }
    cut = margin + 2;
    if w.scrollY > start and foot > start {
        share = (w.scrollY - start) / (foot - start);
        cut = cut + (1.0 if share > 1 else share) * (w.innerHeight - cut);
    }
    seen = found[0] if len(found) > 0 else "";
    for (i, y) in enumerate(tops) {
        if y <= cut {
            seen = found[i];
        }
    }
    return seen;
}

impl keepShown(line: any, key: str) {
    tab: any = line.querySelector('[data-line-step="' + key + '"]') if line and key else None;
    if tab and line.scrollWidth > line.clientWidth {
        box: any = line.getBoundingClientRect();
        at: any = tab.getBoundingClientRect();
        if at.left < box.left or at.right > box.right {
            line.scrollTo({
                "left": line.scrollLeft + at.left - box.left - (box.width - at.width) / 2,
                "behavior": "smooth",
            });
        }
    }
}

impl busiest(counts: list[int]) -> int {
    most = 0;
    for c in counts {
        if c > most {
            most = c;
        }
    }
    return most;
}

impl LineBar(
    name: str,
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    ai: list[bool] = [],
) -> JsxElement {
    has current: str = "",
        lineRef: Ref[any] = Ref(),
        pickedRef: Ref[str] = Ref(""),
        timerRef: Ref[any] = Ref(0);
    peak = busiest(counts);
    shape = ",".join(keys) + "|" + ",".join([str(c) for c in counts]);

    def pick(key: str) {
        if jump(key) {
            pickedRef.current = key;
            current = key;
            window.clearTimeout(timerRef.current);
            timerRef.current = window.setTimeout(lambda { pickedRef.current = ""; }, HOLD_MS);
        }
    }

    useEffect(
        lambda -> any {
            w: any = window;
            watch: any = None;
            main: any = document.querySelector("main");
            onMove: any = lambda {
                if pickedRef.current == "" {
                    current = stepInView(keys);
                }
            };
            onInput: any = lambda { pickedRef.current = ""; };
            w.addEventListener("scroll", onMove, {"passive": True});
            w.addEventListener("resize", onMove);
            for kind in INPUTS {
                w.addEventListener(kind, onInput, {"passive": True, "capture": True});
            }
            if main and w.ResizeObserver {
                watch = new(w.ResizeObserver, onMove);
                watch.observe(main);
            }
            onMove();
            return lambda {
                w.removeEventListener("scroll", onMove);
                w.removeEventListener("resize", onMove);
                for kind in INPUTS {
                    w.removeEventListener(kind, onInput, True);
                }
                if watch {
                    watch.disconnect();
                }
            };
        },
        [shape],
    );
    useEffect(
        lambda {
            line: any = lineRef.current;
            keepShown(line, current);
        },
        [current],
    );

    return <>
        <StepStrip
            keys={keys}
            labels={labels}
            kinds={kinds}
            colors={colors}
            counts={counts}
            ai={ai}
            peak={peak}
            current={current}
            onPick={pick}
        />
        <ol
            ref={lineRef}
            data-step-line="true"
            aria-label={name or "Flow line"}
            className="line-steps list-none max-lg:hidden"
        >
            {
                for (i, key) in enumerate(keys) {
                    <LineStep
                        key={key}
                        stepKey={key}
                        label={labels[i]}
                        kind={kinds[i]}
                        color={colors[i]}
                        count={counts[i]}
                        peak={peak}
                        current={key == current}
                        ai={i < len(ai) and ai[i]}
                        onPick={pick}
                    />
                }
            }
        </ol>
    </>;
}
