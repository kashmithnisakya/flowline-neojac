impl sideHosts(steps: list[StepView], order: list[str]) -> dict[str, str] {
    byId: dict[str, StepView] = {};
    ins: dict[str, list[str]] = {};
    for s in steps {
        byId[s.id] = s;
        ins[s.id] = [];
    }
    for s in steps {
        for nid in s.next_ids {
            if nid in ins and nid != s.id and s.id not in ins[nid] {
                ins[nid] = ins[nid] + [s.id];
            }
        }
    }
    hosts: dict[str, str] = {};
    if len(order) < 3 {
        return hosts;
    }
    for sid in order {
        if sid not in byId {
            continue;
        }
        s = byId[sid];
        if s.kind == "start" or s.kind == "done" {
            continue;
        }
        outs: list[str] = [];
        for nid in s.next_ids {
            if nid in byId and nid != sid and nid not in outs {
                outs.append(nid);
            }
        }
        froms: list[str] = ins[sid];
        if len(outs) != 1 or len(froms) != 1 or outs[0] != froms[0] {
            continue;
        }
        if outs[0] in hosts {
            continue;
        }
        hosts[sid] = outs[0];
    }
    return hosts;
}

impl reachX(kind: str) -> float {
    return DIAMOND_R if kind == "handoff" else GLYPH_R;
}

impl bez(p: list[float], t: float) -> list[float] {
    u = 1.0 - t;
    a = u * u * u;
    b = 3.0 * u * u * t;
    c = 3.0 * u * t * t;
    e = t * t * t;
    return [
        a * p[0] + b * p[2] + c * p[4] + e * p[6],
        a * p[1] + b * p[3] + c * p[5] + e * p[7],
    ];
}

impl arrowHead(tx: float, ty: float, fx: float, fy: float) -> dict[str, any] {
    dx = tx - fx;
    dy = ty - fy;
    n = (dx * dx + dy * dy) ** 0.5;
    if n <= 0.0 {
        n = 1.0;
    }
    ux = dx / n;
    uy = dy / n;
    baseX = tx - ux * ARROW_LEN;
    baseY = ty - uy * ARROW_LEN;
    px = 0.0 - uy * 3.5;
    py = ux * 3.5;
    d = (
        "M"
        + str(tx)
        + " "
        + str(ty)
        + "L"
        + str(baseX + px)
        + " "
        + str(baseY + py)
        + "L"
        + str(baseX - px)
        + " "
        + str(baseY - py)
        + "Z"
    );
    return {"d": d, "bx": baseX, "by": baseY};
}

impl cubicPath(p: list[float]) -> dict[str, any] {
    head = arrowHead(p[6], p[7], p[4], p[5]);
    endX = float(head["bx"]);
    endY = float(head["by"]);
    d = (
        "M"
        + str(p[0])
        + " "
        + str(p[1])
        + "C"
        + str(p[2])
        + " "
        + str(p[3])
        + " "
        + str(p[4] + endX - p[6])
        + " "
        + str(p[5] + endY - p[7])
        + " "
        + str(endX)
        + " "
        + str(endY)
    );
    return {"d": d, "arrow": head["d"]};
}

impl hookAt(p: list[float], leftmost: bool) -> list[float] {
    best = bez(p, 0.0);
    for k in range(1, 25) {
        q = bez(p, float(k) / 24.0);
        if (leftmost and q[0] < best[0]) or (not leftmost and q[0] > best[0]) {
            best = q;
        }
    }
    return best;
}

impl pendants(
    sides: list[str],
    unitW: dict[str, float],
    foot: float,
    labelW: dict[str, float],
    host: str,
) -> dict[str, any] {
    widest = 0.0;
    for sid in sides {
        if unitW[sid] > widest {
            widest = unitW[sid];
        }
    }
    sp = widest + TEXT_GAP;
    sy = foot + SIDE_DROP;
    pos: dict[str, list[float]] = {};
    hooks: list[dict[str, any]] = [];
    left = 0.0;
    right = 0.0;
    for (j, sid) in enumerate(sides) {
        dx = (float(j) - float(len(sides) - 1) / 2.0) * sp;
        pos[sid] = [dx, sy];
        half = unitW[sid] / 2.0;
        if dx - half < left {
            left = dx - half;
        }
        if dx + half > right {
            right = dx + half;
        }
        down = [
            0.0 - HOOK_X,
            foot + 6.0,
            0.0 - HOOK_X - 12.0,
            foot + 26.0,
            dx - GLYPH_R - 28.0,
            sy,
            dx - GLYPH_R - 2.0,
            sy,
        ];
        inKey = host + ">" + sid;
        inEdge = hookAt(down, True);
        inW = labelW[inKey] if inKey in labelW else 0.0;
        inBox = [inEdge[0] - 8.0 - inW, inEdge[1] - LABEL_H / 2.0, inW];
        if inBox[0] < left {
            left = inBox[0];
        }
        hooks.append({"key": inKey, "from": host, "to": sid, "p": down, "box": inBox});
        up = [
            dx + GLYPH_R + 2.0,
            sy,
            dx + GLYPH_R + 28.0,
            sy,
            HOOK_X + 12.0,
            foot + 26.0,
            HOOK_X,
            foot + 6.0,
        ];
        outKey = sid + ">" + host;
        outEdge = hookAt(up, False);
        outW = labelW[outKey] if outKey in labelW else 0.0;
        outBox = [outEdge[0] + 8.0, outEdge[1] - LABEL_H / 2.0, outW];
        if outBox[0] + outW > right {
            right = outBox[0] + outW;
        }
        hooks.append({"key": outKey, "from": sid, "to": host, "p": up, "box": outBox});
    }
    return {"pos": pos, "hooks": hooks, "left": 0.0 - left, "right": right};
}

impl linePlan(
    steps: list[StepView],
    order: list[str],
    unitW: dict[str, float],
    unitH: dict[str, float],
    labelW: dict[str, float],
    room: float = 0.0,
) -> dict[str, any] {
    byId: dict[str, StepView] = {};
    for s in steps {
        byId[s.id] = s;
    }
    hosts = sideHosts(steps, order);
    main: list[str] = [];
    for sid in order {
        if sid in byId and sid not in hosts and sid not in main {
            main.append(sid);
        }
    }
    for s in steps {
        if s.id not in hosts and s.id not in main {
            main.append(s.id);
        }
    }
    sidesOf: dict[str, list[str]] = {};
    for sid in order {
        if sid in hosts {
            got: list[str] = sidesOf[hosts[sid]] if hosts[sid] in sidesOf else [];
            sidesOf[hosts[sid]] = got + [sid];
        }
    }
    hang: dict[str, dict[str, any]] = {};
    leftOf: dict[str, float] = {};
    rightOf: dict[str, float] = {};
    for h in main {
        leftOf[h] = unitW[h] / 2.0;
        rightOf[h] = unitW[h] / 2.0;
        if h in sidesOf {
            hang[h] = pendants(sidesOf[h], unitW, unitH[h], labelW, h);
            if float(hang[h]["left"]) > leftOf[h] {
                leftOf[h] = float(hang[h]["left"]);
            }
            if float(hang[h]["right"]) > rightOf[h] {
                rightOf[h] = float(hang[h]["right"]);
            }
        }
    }

    pitches: list[float] = [];
    total = 0.0;
    for i in range(len(main) - 1) {
        a = main[i];
        b = main[i + 1];
        fwd = a + ">" + b;
        pitch = MIN_PITCH;
        want = (
            reachX(byId[a].kind)
            + reachX(byId[b].kind)
            + LABEL_PAD * 2.0
            + (labelW[fwd] if fwd in labelW else 0.0)
        );
        if want > pitch {
            pitch = want;
        }
        want = (unitW[a] + unitW[b]) / 2.0 + TEXT_GAP;
        if want > pitch {
            pitch = want;
        }
        if a in hang and b in hang {
            want = float(hang[a]["right"]) + float(hang[b]["left"]) + 16.0;
            if want > pitch {
                pitch = want;
            }
        }
        if a in hang and unitH[b] > unitH[a] + 6.0 {
            want = float(hang[a]["right"]) + unitW[b] / 2.0 + 12.0;
            if want > pitch {
                pitch = want;
            }
        }
        if b in hang and unitH[a] > unitH[b] + 6.0 {
            want = float(hang[b]["left"]) + unitW[a] / 2.0 + 12.0;
            if want > pitch {
                pitch = want;
            }
        }
        pitches.append(pitch);
        total = total + pitch;
    }
    if room > 0.0 and total > 0.0 {
        f = (room - leftOf[main[0]] - rightOf[main[len(main) - 1]]) / total;
        if f > SPREAD_MAX {
            f = SPREAD_MAX;
        }
        if f > 1.0 {
            pitches = [gap * f for gap in pitches];
        }
    }

    at: dict[str, list[float]] = {};
    rects: dict[str, list[float]] = {};
    slot: dict[str, int] = {};
    x = 0.0;
    for (i, sid) in enumerate(main) {
        if i > 0 {
            x = x + pitches[i - 1];
        }
        slot[sid] = i;
        at[sid] = [x, 0.0];
        rects[sid] = [
            x - unitW[sid] / 2.0,
            0.0 - MARK_HALF,
            unitW[sid],
            MARK_HALF + unitH[sid],
        ];
    }
    wires: list[dict[str, any]] = [];
    for h in main {
        if h not in hang {
            continue;
        }
        cx = at[h][0];
        hp: dict[str, list[float]] = hang[h]["pos"];
        for sid in sidesOf[h] {
            sx = cx + hp[sid][0];
            sy = hp[sid][1];
            at[sid] = [sx, sy];
            rects[sid] = [
                sx - unitW[sid] / 2.0,
                sy - MARK_HALF,
                unitW[sid],
                MARK_HALF + unitH[sid],
            ];
        }
        hooks: list[dict[str, any]] = hang[h]["hooks"];
        for hk in hooks {
            rp: list[float] = hk["p"];
            hookDrawn = cubicPath([
                rp[0] + cx,
                rp[1],
                rp[2] + cx,
                rp[3],
                rp[4] + cx,
                rp[5],
                rp[6] + cx,
                rp[7],
            ]);
            box: list[float] = hk["box"];
            wires.append({
                "key": hk["key"],
                "from": hk["from"],
                "to": hk["to"],
                "d": hookDrawn["d"],
                "arrow": hookDrawn["arrow"],
                "soft": True,
                "lx": box[0] + cx,
                "ly": box[1],
                "lw": box[2],
                "top": rp[1],
            });
        }
    }

    arcs: list[dict[str, any]] = [];
    for s in steps {
        for nid in s.next_ids {
            if nid == s.id or s.id not in slot or nid not in slot {
                continue;
            }
            key = s.id + ">" + nid;
            lw = labelW[key] if key in labelW else 0.0;
            xa = at[s.id][0];
            xb = at[nid][0];
            if slot[nid] == slot[s.id] + 1 {
                x0 = xa + reachX(s.kind) + 3.0;
                tip = xb - reachX(byId[nid].kind) - 3.0;
                head = arrowHead(tip, 0.0, x0, 0.0);
                wires.append({
                    "key": key,
                    "from": s.id,
                    "to": nid,
                    "d": "M" + str(x0) + " 0H" + str(head["bx"]),
                    "arrow": head["d"],
                    "soft": False,
                    "lx": (x0 + tip) / 2.0 - lw / 2.0,
                    "ly": 0.0 - LABEL_LIFT - LABEL_H,
                    "lw": lw,
                    "top": 0.0,
                });
                continue;
            }
            lo = xa if xa < xb else xb;
            hi = xb if xa < xb else xa;
            mid = (xa + xb) / 2.0;
            arcs.append({
                "key": key,
                "from": s.id,
                "to": nid,
                "xa": xa,
                "xb": xb,
                "span": hi - lo,
                "lo": (mid - lw / 2.0 if mid - lw / 2.0 < lo else lo) - 8.0,
                "hi": (mid + lw / 2.0 if mid + lw / 2.0 > hi else hi) + 8.0,
                "lw": lw,
                "back": slot[nid] < slot[s.id],
            });
        }
    }
    arcs = sorted(arcs, key=lambda (one: dict[str, any]) { float(one["span"]) });
    placed: list[dict[str, any]] = [];
    for arc in arcs {
        level = 1;
        for other in placed {
            if float(other["lo"]) < float(arc["hi"])
                and float(arc["lo"]) < float(other["hi"])
                and int(other["level"]) >= level
            {
                level = int(other["level"]) + 1;
            }
        }
        arc["level"] = level;
        placed.append(arc);
        ax = float(arc["xa"]);
        bx = float(arc["xb"]);
        dirn = 1.0 if bx > ax else -1.0;
        sx = ax + dirn * 5.8;
        ex = bx - dirn * 5.8;
        apex = 0.0 - ARC_RISE - ARC_STEP * float(level - 1);
        lift = (apex + 0.25 * 11.6) / 0.75;
        reach = (ex - sx) * 0.18;
        arcDrawn = cubicPath([
            sx,
            -11.6,
            sx + reach,
            lift,
            ex - reach,
            lift,
            ex,
            -11.6,
        ]);
        aw = float(arc["lw"]);
        wires.append({
            "key": arc["key"],
            "from": arc["from"],
            "to": arc["to"],
            "d": arcDrawn["d"],
            "arrow": arcDrawn["arrow"],
            "soft": bool(arc["back"]),
            "lx": (sx + ex) / 2.0 - aw / 2.0,
            "ly": apex - LABEL_LIFT - LABEL_H,
            "lw": aw,
            "top": apex,
        });
    }

    nb = [0.0, 0.0, 0.0, 0.0];
    first = True;
    for s in steps {
        if s.id not in rects {
            continue;
        }
        r = rects[s.id];
        if first or r[0] < nb[0] {
            nb[0] = r[0];
        }
        if first or r[1] < nb[1] {
            nb[1] = r[1];
        }
        if first or r[0] + r[2] > nb[2] {
            nb[2] = r[0] + r[2];
        }
        if first or r[1] + r[3] > nb[3] {
            nb[3] = r[1] + r[3];
        }
        first = False;
    }
    eb = [nb[0], nb[1], nb[2], nb[3]];
    for w in wires {
        if float(w["top"]) < eb[1] {
            eb[1] = float(w["top"]);
        }
        if float(w["lw"]) <= 0.0 {
            continue;
        }
        if float(w["lx"]) < eb[0] {
            eb[0] = float(w["lx"]);
        }
        if float(w["lx"]) + float(w["lw"]) > eb[2] {
            eb[2] = float(w["lx"]) + float(w["lw"]);
        }
        if float(w["ly"]) < eb[1] {
            eb[1] = float(w["ly"]);
        }
        if float(w["ly"]) + LABEL_H > eb[3] {
            eb[3] = float(w["ly"]) + LABEL_H;
        }
    }
    return {
        "at": at,
        "rects": rects,
        "wires": wires,
        "nodes": nb,
        "extent": eb,
        "hosts": hosts,
    };
}
