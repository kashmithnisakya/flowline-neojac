impl detailOf(z: float) -> str {
    if z < DETAIL_LOW {
        return "low";
    }
    if z > DETAIL_HIGH {
        return "high";
    }
    return "mid";
}

impl nextStop(z: float, dirn: int) -> float {
    if dirn > 0 {
        for v in ZOOM_STOPS {
            if v > z + 0.01 {
                return v;
            }
        }
        return ZOOM_MAX;
    }
    below = ZOOM_MIN;
    for v in ZOOM_STOPS {
        if v < z - 0.01 {
            below = v;
        }
    }
    return below;
}

impl clampZoom(v: float) -> float {
    if v < ZOOM_MIN {
        return ZOOM_MIN;
    }
    if v > ZOOM_MAX {
        return ZOOM_MAX;
    }
    return v;
}

impl nodeTitles(s: StepView, stepTitles: dict[str, list[str]]) -> list[str] {
    shown: list[str] = [];
    if s.id in stepTitles {
        for t in stepTitles[s.id] {
            if len(shown) < 2 {
                shown.append(t);
            }
        }
    }
    return shown;
}

impl nodeHeight(detail: str, shown: int, more: bool) -> float {
    h = NODE_PAD_Y * 2.0 + NAME_LH;
    if detail == "low" {
        return h;
    }
    h = h + 2.0 + META_LH;
    if detail == "high" and (shown > 0 or more) {
        h = h + RULE_H + float(shown) * ROW_LH + (ROW_LH if more else 0.0);
    }
    return h;
}

impl overlapArea(a: list[float], b: list[float]) -> float {
    ox = (a[0] + a[2] if a[0] + a[2] < b[0] + b[2] else b[0] + b[2])
        - (a[0] if a[0] > b[0] else b[0]);
    oy = (a[1] + a[3] if a[1] + a[3] < b[1] + b[3] else b[1] + b[3])
        - (a[1] if a[1] > b[1] else b[1]);
    if ox <= 0.0 or oy <= 0.0 {
        return 0.0;
    }
    return ox * oy;
}

impl polySamples(pts: list[float]) -> list[list[float]] {
    out: list[list[float]] = [];
    i = 0;
    while i + 3 < len(pts) {
        x0 = pts[i];
        y0 = pts[i + 1];
        x1 = pts[i + 2];
        y1 = pts[i + 3];
        ln = ((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0)) ** 0.5;
        n = int(ln / 12.0) + 1;
        k = 0;
        while k < n {
            t = float(k) / float(n);
            out.append([x0 + (x1 - x0) * t, y0 + (y1 - y0) * t]);
            k = k + 1;
        }
        i = i + 2;
    }
    return out;
}

impl placeChips(
    links: list[dict[str, any]], nodes: list[list[float]]
) -> list[dict[str, any]] {
    placed: list[list[float]] = [];
    pairKeys: dict[str, bool] = {};
    for l in links {
        pairKeys[str(l["from"]) + ">" + str(l["to"])] = True;
    }
    ordered: list[dict[str, any]] = [];
    for l in links {
        if str(l["to"]) + ">" + str(l["from"]) in pairKeys {
            ordered.append(l);
        }
    }
    for l in links {
        if str(l["to"]) + ">" + str(l["from"]) not in pairKeys {
            ordered.append(l);
        }
    }
    for l in ordered {
        if not l["text"] {
            continue;
        }
        cw = float(l["cw"]);
        anchors: list[list[float]] = l["anchors"];
        band: list[float] = l["band"] if "band" in l else [];
        tries: list[list[float]] = [];
        for (rank, an) in enumerate(anchors) {
            tries.append([an[0], an[1], float(rank) * 2.0]);
        }
        for level in [0.0, 1.0, 2.0, 3.0] {
            for an in anchors {
                pref = an[4] if an[4] != 0.0 else 1.0;
                flat = an[3] >= an[2];
                for axis in ([0.0, 1.0] if flat else [1.0, 0.0]) {
                    slope = 9.0;
                    if axis == 0.0 and an[3] > 0.01 {
                        slope = an[2] / an[3];
                    } elif axis == 1.0 and an[2] > 0.01 {
                        slope = an[3] / an[2];
                    }
                    lean = slope * (cw if axis == 0.0 else CHIP_H) / 2.0;
                    if lean > 60.0 {
                        continue;
                    }
                    cost = CHIP_BESIDE + level * 18.0 + lean * 0.5;
                    for sd in [pref, 0.0 - pref] {
                        if axis == 0.0 {
                            gap = CHIP_H / 2.0 + lean + 5.0 + level * 12.0;
                            tries.append([an[0], an[1] - sd * gap, cost]);
                        } else {
                            gap = cw / 2.0 + lean + 6.0 + level * 12.0;
                            tries.append([an[0] + sd * gap, an[1], cost]);
                        }
                    }
                }
            }
        }
        tries.sort(key=lambda (tr: list[float]) { tr[2] });
        best: list[float] = [];
        bestScore = -1.0;
        for tr in tries {
            cx = tr[0];
            cy = tr[1];
            rect = [
                cx - cw / 2.0 - 3.0,
                cy - CHIP_H / 2.0 - 3.0,
                cw + 6.0,
                CHIP_H + 6.0,
            ];
            score = tr[2];
            core = [cx - cw / 2.0, cy - CHIP_H / 2.0, cw, CHIP_H];
            for n in nodes {
                score = score + overlapArea(rect, n) * 40.0;
                if overlapArea(core, [n[0] + 6.0, n[1] + 6.0, n[2] - 12.0, n[3] - 12.0])
                    > 0.0
                {
                    score = score + 100000.0;
                }
            }
            for q in placed {
                score = score + overlapArea(rect, q) * 40.0;
                if overlapArea(core, [q[0] + 2.0, q[1] + 2.0, q[2] - 4.0, q[3] - 4.0])
                    > 0.0
                {
                    score = score + 100000.0;
                }
            }
            if len(band) > 0
                and (cy - CHIP_H / 2.0 < band[0] or cy + CHIP_H / 2.0 > band[1])
            {
                score = score + 30000.0;
            }
            for o in links {
                if "samples" not in o {
                    continue;
                }
                weight = 20.0;
                if o["from"] == l["to"] and o["to"] == l["from"] {
                    weight = 40.0;
                } elif o["from"] == l["from"] and o["to"] == l["to"] {
                    continue;
                }
                pts: list[list[float]] = o["samples"];
                for pt in pts {
                    if pt[0] > rect[0]
                        and pt[0] < rect[0] + rect[2]
                        and pt[1] > rect[1]
                        and pt[1] < rect[1] + rect[3]
                    {
                        score = score + weight;
                    }
                }
            }
            if bestScore < 0.0 or score < bestScore {
                bestScore = score;
                best = [cx, cy];
            }
            if score == tr[2] {
                break;
            }
        }
        if len(best) == 0 {
            continue;
        }
        l["cx"] = best[0];
        l["cy"] = best[1];
        placed.append([
            best[0] - cw / 2.0 - 2.0,
            best[1] - CHIP_H / 2.0 - 2.0,
            cw + 4.0,
            CHIP_H + 4.0,
        ]);
    }
    return links;
}
