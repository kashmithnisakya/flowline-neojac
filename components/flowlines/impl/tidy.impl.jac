impl boardOrder(steps: list[StepView]) -> list[StepView] {
    order = [s for s in steps];
    order = sorted(order, key=lambda (s: StepView) { s.sort_order });
    return sorted(order, key=lambda (s: StepView) { s.x });
}

impl neighbours(steps: list[StepView]) -> dict[str, list[str]] {
    known: dict[str, bool] = {};
    out: dict[str, list[str]] = {};
    for s in steps {
        known[s.id] = True;
        out[s.id] = [];
    }
    for s in steps {
        for nid in s.next_ids {
            if nid not in known or nid == s.id {
                continue;
            }
            if nid not in out[s.id] {
                out[s.id].append(nid);
            }
            if s.id not in out[nid] {
                out[nid].append(s.id);
            }
        }
    }
    return out;
}

impl tidyLayout(steps: list[StepView]) -> dict[str, list[float]] {
    order = boardOrder(steps);
    near = neighbours(steps);
    trips: dict[str, bool] = {};
    head = "";
    headOut: list[str] = [];
    lastOrder: float = 0.0;
    mains = 0;
    for s in order {
        trips[s.id] = head != ""
            and len(near[s.id]) == 1
            and head in s.next_ids
            and s.id in headOut
            and s.sort_order > lastOrder;
        if not trips[s.id] {
            head = s.id;
            headOut = s.next_ids;
            mains = mains + 1;
        }
        lastOrder = s.sort_order;
    }
    perCol = 1 if mains <= TIDY_STRAIGHT else 2;
    colOf: dict[str, int] = {};
    rowOf: dict[str, int] = {};
    col = -1;
    held = perCol;
    row = 0;
    depth = 0;
    top = 0;
    lastOrder = 0.0;
    for s in order {
        if trips[s.id] {
            depth = depth + 1;
            rowOf[s.id] = row + depth if row == perCol - 1 else row - depth;
        } elif held < perCol and s.sort_order > lastOrder {
            held = held + 1;
            row = 1 - row;
            depth = 0;
            rowOf[s.id] = row;
        } else {
            col = col + 1;
            held = 1;
            depth = 0;
            rowOf[s.id] = row;
        }
        colOf[s.id] = col;
        if rowOf[s.id] < top {
            top = rowOf[s.id];
        }
        lastOrder = s.sort_order;
    }
    out: dict[str, list[float]] = {};
    for s in order {
        out[s.id] = [
            TIDY_X + float(colOf[s.id]) * TIDY_COL,
            TIDY_Y + float(rowOf[s.id] - top) * TIDY_ROW,
        ];
    }
    return out;
}

impl movedBy(steps: list[StepView], places: dict[str, list[float]]) -> list[str] {
    moved: list[str] = [];
    for s in steps {
        if s.id in places and (places[s.id][0] != s.x or places[s.id][1] != s.y) {
            moved.append(s.id);
        }
    }
    return moved;
}
