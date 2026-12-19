def contentBounds(steps: list[StepView]) -> list[float] {
    still: dict[str, list[float]] = {};
    minX = 0.0;
    minY = 0.0;
    maxX = 0.0;
    maxY = 0.0;
    first = True;
    for s in steps {
        pos: list[float] = stepXY(s, still);
        if first or pos[0] < minX {
            minX = pos[0];
        }
        if first or pos[1] < minY {
            minY = pos[1];
        }
        if first or pos[0] + NODE_W > maxX {
            maxX = pos[0] + NODE_W;
        }
        if first or pos[1] + NODE_H > maxY {
            maxY = pos[1] + NODE_H;
        }
        first = False;
    }
    return [minX, minY, maxX, maxY];
}

def laneTotal(
    steps: list[StepView],
    pose: dict[str, list[float]],
    colOf: dict[str, int],
    z: float,
    stepTitles: dict[str, list[str]],
    low: dict[str, float],
    mid: dict[str, float],
) -> float {
    need = low if detailOf(z) == "low" else mid;
    return float(laneRects(steps, pose, colOf, z, stepTitles, need, 0.0)["total"]);
}

def laneWidthZoom(
    steps: list[StepView],
    pose: dict[str, list[float]],
    colOf: dict[str, int],
    stepTitles: dict[str, list[str]],
    low: dict[str, float],
    mid: dict[str, float],
    availW: float,
) -> float {
    if laneTotal(steps, pose, colOf, LANE_ZOOM_CAP, stepTitles, low, mid) <= availW {
        return LANE_ZOOM_CAP;
    }
    lo = LANE_ZOOM_MIN;
    hi = LANE_ZOOM_CAP;
    k = 0;
    while k < 16 {
        m = (lo + hi) / 2.0;
        if laneTotal(steps, pose, colOf, m, stepTitles, low, mid) <= availW {
            lo = m;
        } else {
            hi = m;
        }
        k = k + 1;
    }
    return lo;
}

def trackPointer(pts: list[list[float]], pid: float, x: float, y: float) -> list[list[float]] {
    out: list[list[float]] = [];
    found = False;
    for p in pts {
        if p[0] == pid {
            out.append([pid, x, y]);
            found = True;
        } else {
            out.append(p);
        }
    }
    if not found {
        out.append([pid, x, y]);
    }
    return out;
}

impl page -> JsxPage {
    has steps: list[StepView] = [],
        projects: list[Project] = cachedProjects(),
        roleRows: list[RoleView] = [],
        roleMembers: list[MemberView] = [],
        lineView: str = "flow",
        projectId: str = currentProject(),
        pickedRef: Ref[str] = Ref(currentProject()),
        loading: bool = True,
        failed: bool = False,
        failKind: str = "server",
        retrying: bool = False,
        lineName: str = "Flow line",
        seeding: bool = False,
        peekId: str = "",
        peekTasks: list[TaskRow] = [],
        peekLoading: bool = False,
        peekTotal: int = 0,
        peekMore: bool = False,
        peekPage: int = 0,
        peekLoadingMore: bool = False,
        peekRef: Ref[any] = Ref(),
        taskOpen: bool = False,
        editTaskId: str = "",
        taskForm: dict[str, str] = BLANK_TASK,
        taskAssignees: list[str] = [],
        taskSaving: bool = False,
        zoom: float = 1.0,
        panX: float = 0.0,
        panY: float = 0.0,
        boxW: float = 0.0,
        boxH: float = 0.0,
        rowW: float = 0.0,
        narrow: bool = False,
        phoneView: str = "list",
        stepTitles: dict[str, list[str]] = {},
        viewportRef: Ref[any] = Ref(),
        rowRef: Ref[any] = Ref(),
        zoomRef: Ref[any] = Ref(),
        panRef: Ref[any] = Ref(),
        fittedRef: Ref[any] = Ref(),
        gestureRef: Ref[any] = Ref(),
        pointersRef: Ref[any] = Ref(),
        spaceRef: Ref[any] = Ref(),
        swallowRef: Ref[any] = Ref(),
        stepsRef: Ref[any] = Ref(),
        canvasRef: Ref[any] = Ref(),
        layoutRef: Ref[any] = Ref(),
        laneFitRef: Ref[any] = Ref(),
        lastFitRef: Ref[any] = Ref(),
        refitRef: Ref[any] = Ref();

    async can with entry {
        await boot();
    }
    useLayoutEffect(
        lambda {
            measureBox();
            fitZoom();
        },
        [len(steps), lineView, boxW, boxH, narrow, phoneView, loading],
    );
    useEffect(
        lambda -> any {
            w: any = window;
            paneEl: any = viewportRef.current;
            paneWatch: any = None;
            if paneEl and w.ResizeObserver {
                paneWatch = new(w.ResizeObserver, lambda { measureBox(); });
                paneWatch.observe(paneEl);
            }
            return lambda {
                if paneWatch {
                    paneWatch.disconnect();
                }
            };
        },
        [loading, narrow, phoneView, len(steps) == 0],
    );
    useEffect(
        lambda -> any {
            onResize: any = lambda { measureBox(); };
            window.addEventListener("resize", onResize);
            w: any = window;
            alive: any = {"on": True};
            if w.document and w.document.fonts {
                w.document.fonts.ready.then(
                    lambda {
                        w.requestAnimationFrame(
                            lambda {
                                if alive["on"] {
                                    refitIfUntouched();
                                }
                            },
                        );
                    },
                );
            }
            return lambda {
                alive["on"] = False;
                window.removeEventListener("resize", onResize);
            };
        },
        [],
    );
    useEffect(
        lambda -> any {
            w: any = window;
            media: any = w.matchMedia("(max-width: 639px)");
            narrow = bool(media.matches);
            onChange: any = lambda (e: any) { narrow = bool(e.matches); };
            media.addEventListener("change", onChange);
            return lambda { media.removeEventListener("change", onChange); };
        },
        [],
    );
    useEffect(
        lambda -> any {
            onPick: any = lambda (e: any) { adoptProject(str(e.detail or "")) };
            window.addEventListener("flowline:project", onPick);
            return lambda { window.removeEventListener("flowline:project", onPick); };
        },
        [],
    );
    useEffect(
        lambda -> any {
            view: any = viewportRef.current;
            handler: any = lambda (e: any) { onWheel(e); };
            if view {
                view.addEventListener("wheel", handler, {"passive": False});
            }
            return lambda {
                if view {
                    view.removeEventListener("wheel", handler);
                }
            };
        },
        [loading, narrow, phoneView, len(steps) == 0],
    );
    useEffect(
        lambda -> any {
            onKey: any = lambda (e: any) { onKeyDown(e); };
            onUp: any = lambda (e: any) {
                if e.key == " " {
                    spaceRef.current = False;
                }
            };
            window.addEventListener("keydown", onKey, True);
            window.addEventListener("keyup", onUp);
            return lambda {
                window.removeEventListener("keydown", onKey, True);
                window.removeEventListener("keyup", onUp);
            };
        },
        [],
    );

    async def boot {
        startPid = currentProject();
        pickedRef.current = startPid;
        projectId = startPid;
        storedView = localStorage.getItem("flowline_wf_view") or "";
        if storedView == "lanes" {
            lineView = "lanes";
        }
        w: any = window;
        loaded: any = await together([loadShared(), reload(startPid)]);
        rows: list[Project] = loaded[0].value;
        known = False;
        for p in rows {
            if jid(p) == startPid and p.active {
                known = True;
            }
        }
        if not known {
            fallback = defaultProject(rows);
            if not startPid {
                pickedRef.current = fallback;
                projectId = fallback;
            }
            pickProject(fallback);
        }
    }
    async def loadShared -> list[Project] {
        ws = await loadWorkspace();
        rows: list[Project] = ws["projects"];
        projects = rows;
        roleRows = ws["roles"];
        roleMembers = ws["members"];
        if ws["ok"] and ws["flow_name"] {
            lineName = ws["flow_name"];
        }
        return rows;
    }
    async def reload(pid: str) {
        try {
            result = await (root spawn GetFlowLine(project_id=pid));
            fresh: list[StepView] = result.reports[0] if result.reports else [];
            steps = fresh;
            loadTitles(fresh);
            failed = False;
        } except Exception as e {
            failed = True;
            failKind = failureOf(e);
            if len(steps) > 0 {
                toast.error("Failed to load your flow line");
            }
        }
        loading = False;
    }
    async def retryLoad {
        if retrying {
            return;
        }
        retrying = True;
        await boot();
        retrying = False;
    }
    async def seedLine {
        if seeding {
            return;
        }
        seeding = True;
        pid = projectId;
        try {
            result = await (root spawn SeedWorkspace());
            fresh: list[StepView] = result.reports[0] if result.reports else [];
            if len(fresh) > 0 {
                forgetWorkspace();
                await reload(pid);
            } else {
                toast.error("The flow line could not be set up");
            }
        } except Exception as e {
            toast.error("Failed to set up the flow line");
        }
        seeding = False;
    }
    async def adoptProject(v: str) {
        if v == pickedRef.current {
            return;
        }
        pickedRef.current = v;
        openStep = peekId;
        projectId = v;
        await reload(v);
        await refreshPeek(openStep, v);
    }
    async def peekStep(stepId: str) {
        if swallowed() {
            return;
        }
        if peekId == stepId {
            closePeek();
            return;
        }
        peekId = stepId;
        peekTasks = [];
        peekLoading = True;
        revealStep(stepId);
        await refreshPeek(stepId, projectId);
        peekLoading = False;
    }
    async def refreshPeek(stepId: str, pid: str) {
        if not stepId {
            return;
        }
        wanted = peekPage if peekPage > 1 else 1;
        rows: list[TaskRow] = [];
        try {
            step = 1;
            while step <= wanted and step <= 20 {
                result = await (
                    root spawn ListStepTasks(
                        step_id=stepId, project_id=pid, page=step, page_size=50
                    )
                );
                got: TaskPage | None = result.reports[0] if result.reports else None;
                if not got {
                    break;
                }
                rows = rows + got.rows;
                peekTotal = got.total;
                peekMore = got.has_more;
                peekPage = step;
                if not got.has_more {
                    break;
                }
                step = step + 1;
            }
            peekTasks = rows;
        } except Exception as e {
            toast.error("Could not load the work on that step");
        }
    }
    async def morePeek {
        stepId = peekId;
        pid = projectId;
        wanted = peekPage + 1;
        if not stepId or peekLoadingMore {
            return;
        }
        peekLoadingMore = True;
        have = [t for t in peekTasks];
        try {
            result = await (
                root spawn ListStepTasks(step_id=stepId, project_id=pid, page=wanted, page_size=50)
            );
            got: TaskPage | None = result.reports[0] if result.reports else None;
            if got and peekRef.current == stepId {
                peekTasks = have + got.rows;
                peekTotal = got.total;
                peekMore = got.has_more;
                peekPage = wanted;
            }
        } except Exception as e {
            toast.error("Could not load more of that step");
        }
        peekLoadingMore = False;
    }
    def loadTitles(fresh: list[StepView]) {
        got: dict[str, list[str]] = {};
        for s in fresh {
            if s.task_count > 0 {
                got[s.id] = s.task_titles;
            }
        }
        stepTitles = got;
    }
    def closePeek {
        if swallowed() {
            return;
        }
        peekId = "";
        peekTasks = [];
        peekLoading = False;
        peekTotal = 0;
        peekMore = False;
        peekPage = 0;
    }
    def revealStep(stepId: str) {
        view: any = viewportRef.current;
        if not view or narrow or docksPanel() {
            return;
        }
        rects = drawnRects();
        if stepId not in rects {
            return;
        }
        r = rects[stepId];
        lanes = lineView == "lanes";
        pan: list[float] = panRef.current or [panX, panY];
        nx = pan[0];
        right = float(view.clientWidth) - PANEL_W - 28.0;
        left = (laneLabelW() + 16.0) if lanes else 16.0;
        if nx + r[0] + r[2] > right {
            nx = right - r[0] - r[2];
        }
        if nx + r[0] < left {
            nx = left - r[0];
        }
        if nx != pan[0] {
            applyPan(nx, pan[1]);
        }
    }
    def openTask(tid: str) {
        found = [t for t in peekTasks if t.id == tid];
        if len(found) == 0 {
            return;
        }
        peekTask = found[0];
        key = peekId;
        for st in steps {
            if st.id == peekTask.step_id {
                key = st.id;
            }
        }
        editTaskId = peekTask.id;
        taskForm = {
            "title": peekTask.title,
            "category": peekTask.category,
            "tags": ", ".join(peekTask.tags),
            "estimate": fmtEstimate(peekTask.estimate) if peekTask.estimate > 0.0 else "",
            "project": peekTask.project_id,
            "priority": peekTask.priority,
            "status": key,
            "due_date": peekTask.due_date,
            "start_date": peekTask.start_date,
            "notes": "",
            "issue": peekTask.issue_link,
            "pr": peekTask.pr_link,
            "reviewer": peekTask.reviewer_id or "none",
            "review_due": peekTask.review_due,
        };
        taskAssignees = peekTask.assignee_ids;
        taskOpen = True;
    }
    def replacePeekRow(view: TaskView) {
        peekTasks = [view if t.id == view.id else t for t in peekTasks];
    }
    def absorbDetails(view: TaskView) {
        if view.id != editTaskId {
            return;
        }
        updated = {**taskForm};
        updated["notes"] = view.notes;
        taskForm = updated;
    }
    def setTaskField(key: str, value: str) {
        updated = {**taskForm};
        updated[key] = value;
        taskForm = updated;
    }
    def toggleTaskAssignee(memberId: str) {
        if memberId in taskAssignees {
            taskAssignees = [a for a in taskAssignees if a != memberId];
        } else {
            taskAssignees = taskAssignees + [memberId];
        }
    }
    async def saveTask {
        title = taskForm["title"].strip();
        if not title or not editTaskId {
            return;
        }
        project = taskForm["project"];
        if not project {
            toast.error("Pick a project for this task");
            return;
        }
        taskSaving = True;
        reviewer = taskForm["reviewer"] if taskForm["reviewer"] != "none" else "";
        landing = taskForm["status"];
        fromStep = peekId;
        landedName = stepName(landing);
        pid = projectId;
        refusal = moveRefusal(steps, landing, fromStep, taskForm["due_date"], taskForm["pr"]);
        if refusal {
            toast.error(refusal);
            taskSaving = False;
            return;
        }
        try {
            if project {
                added = 0;
                for aid in taskAssignees {
                    onProject = False;
                    for m in roleMembers {
                        if m.id == aid and project in m.project_ids {
                            onProject = True;
                        }
                    }
                    if not onProject {
                        await (root spawn AssignToProject(member_id=aid, project_id=project));
                        added = added + 1;
                        forgetWorkspace();
                    }
                }
                if added > 0 {
                    toast.success("Added " + str(added) + " assignee(s) to the project");
                }
            }
            saved = await (
                root spawn UpdateTask(
                    task_id=editTaskId,
                    title=title,
                    category=taskForm["category"],
                    tags=[s.strip() for s in taskForm["tags"].split(",") if s.strip()],
                    estimate=parseEstimate(taskForm["estimate"]),
                    priority=taskForm["priority"],
                    status=mappedStatus(landing),
                    step_id=landing,
                    due_date=taskForm["due_date"],
                    start_date=taskForm["start_date"],
                    notes=taskForm["notes"],
                    issue_link=taskForm["issue"].strip(),
                    pr_link=taskForm["pr"].strip(),
                    reviewer_id=reviewer,
                    review_due=taskForm["review_due"],
                    assignee_ids=taskAssignees,
                    project_id=project,
                )
            );
            taskOpen = False;
            recountProjects();
            await reload(pid);
            await refreshPeek(fromStep, pid);
            if len(saved.reports or []) > 0 and saved.reports[0].refused {
                toast.error(saved.reports[0].refused);
            } elif landing != fromStep and landedName {
                toast.success("Saved · moved to " + landedName);
            }
        } except Exception as e {
            toast.error("Failed to save task");
        }
        taskSaving = False;
    }
    async def deleteTask {
        if not editTaskId {
            return;
        }
        taskSaving = True;
        fromStep = peekId;
        pid = projectId;
        try {
            await (root spawn DeleteTask(task_id=editTaskId));
            taskOpen = False;
            recountProjects();
            await reload(pid);
            await refreshPeek(fromStep, pid);
        } except Exception as e {
            toast.error("Failed to delete task");
        }
        taskSaving = False;
    }
    def stepName(key: str) -> str {
        for st in steps {
            if st.id == key {
                return st.name;
            }
        }
        return "";
    }
    def mappedStatus(key: str) -> str {
        for st in steps {
            if st.id == key {
                return KIND_STATUS[st.kind] if st.kind in KIND_STATUS else "In Progress";
            }
        }
        return "In Progress";
    }
    def switchView(v: str) {
        chosen = "lanes" if v == "lanes" else "flow";
        lineView = chosen;
        localStorage.setItem("flowline_wf_view", chosen);
    }
    def lanePlan -> dict[str, any] {
        if lineView != "lanes" or len(steps) == 0 or (narrow and phoneView == "list") {
            return {"positions": {}, "lanes": [], "laneOf": {}, "colOf": {}};
        }
        hint = float(laneFitRef.current) if laneFitRef.current else 0.0;
        return laneLayout(steps, roleRows, roleMembers, boxW, boxH, laneLabelW() + 40.0, hint);
    }
    def laneLabelW -> float {
        return LANE_LABEL_NARROW if narrow else LANE_LABEL_W;
    }
    def zoomStep(dirn: int) {
        view: any = viewportRef.current;
        if not view {
            return;
        }
        z1 = float(zoomRef.current) if zoomRef.current else zoom;
        zoomTo(nextStop(z1, dirn), float(view.clientWidth) / 2.0, float(view.clientHeight) / 2.0);
    }
    def zoomActual {
        view: any = viewportRef.current;
        if not view {
            return;
        }
        zoomTo(1.0, float(view.clientWidth) / 2.0, float(view.clientHeight) / 2.0);
    }
    def zoomTo(z: float, sx: float, sy: float) {
        lanes = lineView == "lanes";
        target = clampZoom(z);
        if lanes and target < LANE_ZOOM_MIN {
            target = LANE_ZOOM_MIN;
        }
        z1 = float(zoomRef.current) if zoomRef.current else zoom;
        if z1 <= 0.0 {
            z1 = 1.0;
        }
        pan: list[float] = panRef.current or [panX, panY];
        g = (laneLabelW() + 16.0) if lanes else 0.0;
        nx = sx - g - (sx - pan[0] - g) * target / z1;
        ny = sy - (sy - pan[1]) * target / z1;
        if lanes {
            before = panRects(z1);
            after = panRects(target);
            px = sx - pan[0];
            py = sy - pan[1];
            best = "";
            bestD = -1.0;
            for s in steps {
                if s.id in before and s.id in after {
                    r = before[s.id];
                    ddx = px - (r[0] + r[2] / 2.0);
                    ddy = py - (r[1] + r[3] / 2.0);
                    d = ddx * ddx + ddy * ddy;
                    if bestD < 0.0 or d < bestD {
                        bestD = d;
                        best = s.id;
                    }
                }
            }
            if best {
                o = before[best];
                n = after[best];
                nx = sx - (n[0] + n[2] / 2.0) - (px - o[0] - o[2] / 2.0) * target / z1;
                ny = sy - (n[1] + n[3] / 2.0) - (py - o[1] - o[3] / 2.0) * target / z1;
            }
        }
        zoomRef.current = target;
        zoom = target;
        applyPan(nx, ny);
    }
    def applyPan(x: float, y: float) {
        view: any = viewportRef.current;
        nx = x;
        ny = y;
        if view {
            z = float(zoomRef.current) if zoomRef.current else zoom;
            lanes = lineView == "lanes";
            box = contentBox(z);
            laid: any = layoutRef.current;
            mL = 0.0;
            mT = 0.0;
            mR = 0.0;
            mB = 0.0;
            if laid {
                nb: list[float] = laid["nodes"];
                eb: list[float] = laid["extent"];
                mL = nb[0] - eb[0];
                mT = nb[1] - eb[1];
                mR = eb[2] - nb[2];
                mB = eb[3] - nb[3];
            }
            vx0 = laneLabelW() if lanes else 0.0;
            left = box[0] - mL;
            right = box[2] + mR;
            if lanes and left > vx0 {
                left = vx0;
            }
            if lanes {
                right = right + PAN_MARGIN;
            }
            nx = panAxis(nx, left, right, vx0, float(view.clientWidth), lanes);
            ny = panAxis(
                ny,
                box[1] if lanes else box[1] - mT,
                box[3] if lanes else box[3] + mB,
                0.0,
                float(view.clientHeight),
                lanes,
            );
        }
        panRef.current = [nx, ny];
        panX = nx;
        panY = ny;
    }
    def panAxis(want: float, lo: float, hi: float, v0: float, v1: float, pinned: bool) -> float {
        gap = 0.0 if pinned else PAN_MARGIN;
        span = hi - lo;
        room = v1 - v0;
        if span + 2.0 * gap <= room + 0.5 {
            return 0.0 if pinned else v0 + (room - span) / 2.0 - lo;
        }
        least = v1 - gap - hi;
        most = v0 + gap - lo;
        if want < least {
            return least;
        }
        if want > most {
            return most;
        }
        return want;
    }
    def contentBox(z: float) -> list[float] {
        lanes = lineView == "lanes";
        bands: list[dict[str, any]] = lanePlan()["lanes"] if lanes else [];
        rects = panRects(z);
        x0 = 0.0;
        y0 = 0.0;
        x1 = 0.0;
        y1 = 0.0;
        first = True;
        for s in steps {
            if s.id not in rects {
                continue;
            }
            r = rects[s.id];
            if first or r[0] < x0 {
                x0 = r[0];
            }
            if first or r[1] < y0 {
                y0 = r[1];
            }
            if first or r[0] + r[2] > x1 {
                x1 = r[0] + r[2];
            }
            if first or r[1] + r[3] > y1 {
                y1 = r[1] + r[3];
            }
            first = False;
        }
        if lanes and len(bands) > 0 {
            y0 = 0.0;
            for b in bands {
                bandEnd = (float(b["y"]) + float(b["h"])) * z;
                if bandEnd > y1 {
                    y1 = bandEnd;
                }
            }
        }
        return [x0, y0, x1, y1];
    }
    def panRects(z: float) -> dict[str, list[float]] {
        laid: any = layoutRef.current;
        need: dict[str, float] = {};
        if laid {
            need = laid["needLow"] if detailOf(z) == "low" else laid["needMid"];
        }
        if lineView == "lanes" {
            if laid and detailOf(z) != "low" {
                need = laid["needLane"];
            }
            plan = lanePlan();
            return laneRects(
                steps, plan["positions"], plan["colOf"], z, stepTitles, need, laneLabelW() + 16.0
            )["rects"];
        }
        still: dict[str, list[float]] = {};
        return nodeRects(steps, still, z, stepTitles, 0.0, NODE_H, need);
    }
    def drawnRects -> dict[str, list[float]] {
        laid: any = layoutRef.current;
        if laid {
            return laid["rects"];
        }
        z = float(zoomRef.current) if zoomRef.current else zoom;
        noLive: dict[str, list[float]] = {};
        return nodeRects(stepsRef.current or [], noLive, z, stepTitles, 0.0, NODE_H);
    }
    def measureBox {
        view: any = viewportRef.current;
        if not view {
            return;
        }
        w = float(view.clientWidth);
        h = float(view.clientHeight);
        resized = w != boxW or h != boxH;
        if w != boxW {
            boxW = w;
        }
        if h != boxH {
            boxH = h;
        }
        rowEl: any = rowRef.current;
        rowNow = float(rowEl.clientWidth) if rowEl else 0.0;
        if rowNow != rowW {
            rowW = rowNow;
        }
        if resized and fittedRef.current {
            panNow: list[float] = panRef.current or [panX, panY];
            applyPan(panNow[0], panNow[1]);
        }
    }
    def fitZoom {
        view: any = viewportRef.current;
        if not view or len(steps) == 0 {
            zoomRef.current = 1.0;
            zoom = 1.0;
            panRef.current = [0.0, 0.0];
            panX = 0.0;
            panY = 0.0;
            return;
        }
        lanes = lineView == "lanes";
        w = float(view.clientWidth);
        h = float(view.clientHeight);
        laid: any = layoutRef.current;
        if lanes {
            natural = laneLayout(steps, roleRows, roleMembers);
            low: dict[str, float] = laid["needLow"] if laid else {};
            mid: dict[str, float] = laid["needLane"] if laid else {};
            zw = laneWidthZoom(
                steps,
                natural["positions"],
                natural["colOf"],
                stepTitles,
                low,
                mid,
                w - laneLabelW() - 40.0,
            );
            naturalH = float(natural["naturalH"]);
            zh = h / naturalH if naturalH > 0.0 else LANE_ZOOM_CAP;
            best = zw if zw < zh else zh;
            cap = laneFitCap(h, naturalH);
            if best > cap {
                best = cap;
            }
            if best < LANE_ZOOM_MIN {
                best = LANE_ZOOM_MIN;
            }
            laneFitRef.current = best;
            zoomRef.current = best;
            zoom = best;
            panRef.current = [0.0, 0.0];
            panX = 0.0;
            panY = 0.0;
            lastFitRef.current = [best, 0.0, 0.0];
        } else {
            bounds = contentBounds(steps);
            spanW = bounds[2] - bounds[0];
            spanH = bounds[3] - bounds[1];
            mL = 0.0;
            mT = 0.0;
            mR = 0.0;
            mB = 0.0;
            if laid {
                nb: list[float] = laid["nodes"];
                eb: list[float] = laid["extent"];
                mL = nb[0] - eb[0];
                mT = nb[1] - eb[1];
                mR = eb[2] - nb[2];
                mB = eb[3] - nb[3];
            }
            padL = mL + 12.0 if mL + 12.0 > FIT_PAD else FIT_PAD;
            padT = mT + 12.0 if mT + 12.0 > FIT_PAD else FIT_PAD;
            padR = mR + 12.0 if mR + 12.0 > FIT_PAD else FIT_PAD;
            padB = mB + 12.0 if mB + 12.0 > FIT_PAD else FIT_PAD;
            availW = w - padL - padR;
            availH = h - padT - padB;
            if spanW <= 0.0 or spanH <= 0.0 or availW <= 0.0 or availH <= 0.0 {
                return;
            }
            byW = availW / spanW;
            byH = availH / spanH;
            best = clampZoom(byW if byW < byH else byH);
            if best > 1.0 {
                best = 1.0;
            }
            for _ in range(6) {
                drawn = contentBox(best);
                overW = (drawn[2] - drawn[0]) / availW;
                overH = (drawn[3] - drawn[1]) / availH;
                over = overW if overW > overH else overH;
                if over > 1.0 {
                    best = clampZoom(best / over);
                }
            }
            zoomRef.current = best;
            zoom = best;
            box = contentBox(best);
            cw = box[2] - box[0];
            ch = box[3] - box[1];
            px = padL + (availW - cw) / 2.0 - box[0] if cw <= availW + 4.0 else 12.0 - box[0] + mL;
            py = padT + (availH - ch) / 2.0 - box[1] if ch <= availH + 4.0 else 12.0 - box[1] + mT;
            panRef.current = [px, py];
            panX = px;
            panY = py;
            lastFitRef.current = [best, px, py];
        }
        fittedRef.current = True;
        if not refitRef.current {
            refitRef.current = True;
            window.requestAnimationFrame(
                lambda {
                    fitZoom();
                    refitRef.current = False;
                },
            );
        }
    }
    def docksPanel -> bool {
        return not narrow and rowW - DOCK_W >= DOCK_ROOM;
    }
    def refitIfUntouched {
        last: any = lastFitRef.current;
        pan: list[float] = panRef.current or [panX, panY];
        z = float(zoomRef.current) if zoomRef.current else zoom;
        if last and last[0] == z and last[1] == pan[0] and last[2] == pan[1] {
            fitZoom();
        }
    }
    def onWheel(e: any) {
        view: any = viewportRef.current;
        if not view {
            return;
        }
        e.preventDefault();
        box: any = view.getBoundingClientRect();
        sx = float(e.clientX) - float(box.left);
        sy = float(e.clientY) - float(box.top);
        unit = 16.0 if e.deltaMode == 1 else 1.0;
        dx = float(e.deltaX) * unit;
        dy = float(e.deltaY) * unit;
        if e.ctrlKey or e.metaKey {
            step = 0.0 - dy * 0.01;
            if step > 0.5 {
                step = 0.5;
            }
            if step < -0.5 {
                step = -0.5;
            }
            z1 = float(zoomRef.current) if zoomRef.current else zoom;
            zoomTo(z1 * (2.0 ** step), sx, sy);
            return;
        }
        if e.shiftKey and dx == 0.0 {
            dx = dy;
            dy = 0.0;
        }
        pan: list[float] = panRef.current or [panX, panY];
        applyPan(pan[0] - dx, pan[1] - dy);
    }
    def onKeyDown(e: any) {
        w: any = window;
        dialogOpen = bool(w.document.querySelector("[role=dialog][data-state=open], [role=menu]"));
        if e.key == "Escape" {
            if peekRef.current and not dialogOpen {
                closePeek();
            }
            return;
        }
        target: any = e.target;
        tag = str(target.tagName if target and target.tagName else "").lower();
        typing = tag == "input"
            or tag == "textarea"
            or tag == "select"
            or bool(target and target.isContentEditable);
        if typing or dialogOpen or e.ctrlKey or e.metaKey or e.altKey {
            return;
        }
        if not viewportRef.current {
            return;
        }
        k = str(e.key);
        if k == "f" or k == "F" or k == "0" {
            e.preventDefault();
            fitZoom();
        } elif k == "+" or k == "=" {
            e.preventDefault();
            zoomStep(1);
        } elif k == "-" or k == "_" {
            e.preventDefault();
            zoomStep(-1);
        } elif k == " " and tag != "button" and tag != "a" {
            e.preventDefault();
            spaceRef.current = True;
        }
    }
    def swallowed -> bool {
        stamp: any = swallowRef.current;
        if not stamp {
            return False;
        }
        swallowRef.current = 0;
        return float(new(Date).getTime()) - float(stamp) < 500.0;
    }
    def beginDrag(e: any) {
        target: any = e.target;
        if target and target.closest and target.closest("[data-panel], input, textarea, a") {
            return;
        }
        if e.pointerType == "mouse" and e.button != 0 and e.button != 1 {
            return;
        }
        pts: list[list[float]] = trackPointer(
            pointersRef.current or [], float(e.pointerId), float(e.clientX), float(e.clientY)
        );
        pointersRef.current = pts;
        pan: list[float] = panRef.current or [panX, panY];
        if len(pts) >= 2 {
            a = pts[0];
            b = pts[1];
            d = ((a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2])) ** 0.5;
            gestureRef.current = {
                "kind": "pinch",
                "d0": d if d > 1.0 else 1.0,
                "z0": float(zoomRef.current) if zoomRef.current else zoom,
            };
            return;
        }
        panStart: dict[str, any] = {
            "kind": "pan",
            "x0": float(e.clientX),
            "y0": float(e.clientY),
            "px": pan[0],
            "py": pan[1],
            "moved": False,
        };
        if e.button == 1 or spaceRef.current {
            e.preventDefault();
        }
        gestureRef.current = panStart;
    }
    def moveDrag(e: any) {
        pts: list[list[float]] = trackPointer(
            pointersRef.current or [], float(e.pointerId), float(e.clientX), float(e.clientY)
        );
        pointersRef.current = pts;
        surface: any = e.currentTarget;
        g: any = gestureRef.current;
        if g and g["kind"] == "pinch" and len(pts) >= 2 {
            a = pts[0];
            b = pts[1];
            d = ((a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2])) ** 0.5;
            box: any = surface.getBoundingClientRect();
            zoomTo(
                float(g["z0"]) * d / float(g["d0"]),
                (a[1] + b[1]) / 2.0 - float(box.left),
                (a[2] + b[2]) / 2.0 - float(box.top),
            );
            return;
        }
        if g and g["kind"] == "pan" {
            dx = float(e.clientX) - float(g["x0"]);
            dy = float(e.clientY) - float(g["y0"]);
            if not g["moved"] {
                if dx * dx + dy * dy < 16.0 {
                    return;
                }
                g["moved"] = True;
                try {
                    surface.setPointerCapture(e.pointerId);
                } except Exception as err {
                    g["moved"] = True;
                }
                surface.style.cursor = "grabbing";
            }
            applyPan(float(g["px"]) + dx, float(g["py"]) + dy);
        }
    }
    def endDrag(e: any) {
        remaining: list[list[float]] = [];
        for p in (pointersRef.current or []) {
            if p[0] != float(e.pointerId) {
                remaining.append(p);
            }
        }
        pointersRef.current = remaining;
        surface: any = e.currentTarget;
        g: any = gestureRef.current;
        if g and g["kind"] == "pinch" {
            if len(remaining) < 2 {
                gestureRef.current = None;
                swallowRef.current = new(Date).getTime();
            }
            return;
        }
        if g and g["kind"] == "pan" {
            gestureRef.current = None;
            if surface {
                surface.style.cursor = "";
            }
            if g["moved"] {
                swallowRef.current = new(Date).getTime();
            }
        }
    }

    peekRef.current = peekId;
    stepsRef.current = steps;
    if zoomRef.current is None {
        zoomRef.current = zoom;
    }

    peeked = [s for s in steps if s.id == peekId];
    noMoves: dict[str, list[float]] = {};
    activeProjects = [p for p in projects if p.active];
    activeMembers = [m for m in roleMembers if m.active];
    showList = narrow and phoneView == "list";
    laneMode = lineView == "lanes";
    plan: dict[str, any] = lanePlan();
    lanePose: dict[str, list[float]] = plan["positions"];
    laneBands: list[dict[str, any]] = plan["lanes"];
    laneOfStep: dict[str, str] = plan["laneOf"] if "laneOf" in plan else {};
    laneColOf: dict[str, int] = plan["colOf"] if "colOf" in plan else {};
    listPlan: dict[str, any] = laneLayout(steps, roleRows, roleMembers)
        if showList
        else {"colOf": {}};
    listCols: dict[str, int] = listPlan["colOf"];
    ownerNames: list[str] = [];
    for s in steps {
        owner = s.owner.strip() if s.owner else "";
        if owner and owner != "anyone" and owner not in ownerNames {
            ownerNames.append(owner);
        }
    }
    rolesOwning = 0;
    for rr in roleRows {
        if rr.name in ownerNames {
            rolesOwning = rolesOwning + 1;
        }
    }

    projectName = "";
    for p in activeProjects {
        if jid(p) == projectId {
            projectName = p.name;
        }
    }
    peekScope = "in " + projectName if projectName else "in this project";
    stepOrder = [st for st in steps];
    stepOrder = sorted(stepOrder, key=lambda (st: StepView) { st.sort_order });
    stepOrder = sorted(stepOrder, key=lambda (st: StepView) { st.x });
    colKeys: list[str] = [];
    colLabels: list[str] = [];
    handoffKeys: list[str] = [];
    placeOf: dict[str, str] = {};
    for (stepAt, st) in enumerate(stepOrder) {
        placeOf[st.id] = "step " + str(stepAt + 1) + " of " + str(len(stepOrder));
        colKeys.append(st.id);
        colLabels.append(st.name);
        if st.kind in HANDOFF_KINDS {
            handoffKeys.append(st.id);
        }
    }
    taskCategories: list[str] = [];
    for t in peekTasks {
        if t.category and t.category not in taskCategories {
            taskCategories.append(t.category);
        }
    }

    byId: dict[str, StepView] = {};
    for s in steps {
        byId[s.id] = s;
    }
    linkCount = 0;
    startCount = 0;
    doneCount = 0;
    usedKinds: list[str] = [];
    for s in steps {
        if s.kind == "start" {
            startCount = startCount + 1;
        }
        if s.kind == "done" {
            doneCount = doneCount + 1;
        }
        for nid in s.next_ids {
            if nid in byId {
                linkCount = linkCount + 1;
            }
        }
    }
    for k in KIND_ORDER {
        for s in steps {
            if s.kind == k and k not in usedKinds {
                usedKinds.append(k);
            }
        }
    }
    hasBack = False;
    for s in steps {
        for nid in s.next_ids {
            if nid in byId and byId[nid].sort_order < s.sort_order {
                hasBack = True;
            }
        }
    }

    issues: list[str] = [];
    if len(steps) > 0 {
        if startCount == 0 {
            issues.append("No start step, so new work has nowhere to land.");
        }
        if doneCount == 0 {
            issues.append("No done step, so work has nowhere to finish.");
        }
        if startCount > 0 {
            seen: dict[str, bool] = {};
            frontier: list[str] = [];
            for s in steps {
                if s.kind == "start" {
                    frontier.append(s.id);
                    seen[s.id] = True;
                }
            }
            at: int = 0;
            while at < len(frontier) {
                current: str = frontier[at];
                at = at + 1;
                for nid in byId[current].next_ids {
                    if nid in byId and nid not in seen {
                        seen[nid] = True;
                        frontier.append(nid);
                    }
                }
            }
            stranded: int = 0;
            for s in steps {
                if s.id not in seen {
                    stranded = stranded + 1;
                }
            }
            if stranded > 0 {
                issues.append(
                    str(stranded)
                        + (" step has" if stranded == 1 else " steps have")
                        + " no path from a start step.",
                );
            }
        }
        if doneCount > 0 {
            reach: dict[str, bool] = {};
            backlog: list[str] = [];
            for s in steps {
                if s.kind == "done" {
                    backlog.append(s.id);
                    reach[s.id] = True;
                }
            }
            at2: int = 0;
            while at2 < len(backlog) {
                current2: str = backlog[at2];
                at2 = at2 + 1;
                for pid in byId[current2].prev_ids {
                    if pid in byId and pid not in reach {
                        reach[pid] = True;
                        backlog.append(pid);
                    }
                }
            }
            noPath: int = 0;
            for s in steps {
                if s.id not in reach {
                    noPath = noPath + 1;
                }
            }
            if noPath > 0 {
                issues.append(
                    str(noPath)
                        + (" step has" if noPath == 1 else " steps have")
                        + " no path to a done step.",
                );
            }
        }
    }

    showFailed = not loading and failed and len(steps) == 0;
    showEmpty = not loading and not failed and len(steps) == 0;
    peekBeside = docksPanel();
    canvasH = "max(20rem, calc(100dvh - 17rem))"
        if narrow
        else "max(24rem, calc(100dvh - 12.75rem))";

    def toolbarRow(pending: bool) -> JsxElement {
        return <FlowToolbar
            narrow={narrow}
            showList={showList}
            phoneView={phoneView}
            lineView={lineView}
            zoom={zoom}
            pending={pending}
            onPhoneView={lambda (v: str) { phoneView = v; }}
            onView={switchView}
            onZoom={zoomStep}
            onActual={zoomActual}
            onFit={lambda {
                fittedRef.current = False;
                fitZoom();
            }}
        />;
    }

    def loadFrame -> JsxElement {
        return <div className="flex min-w-0 flex-col gap-3" aria-busy="true">
            {toolbarRow(True)}
            <FlowSkeleton canvasH={canvasH} showKey={not showList} />
        </div>;
    }

    return <div className="flex w-full min-w-0 flex-col gap-3">
        <ProjectHead
            projects={activeProjects}
            project={projectId}
            view="flowline"
            actions={None if showFailed or showEmpty else <FlowTitle lineName={lineName} steps={len(steps)} transitions={linkCount} roles={rolesOwning} roleTotal={len(roleRows)} pending={loading} />}
        />
        <Reveal ready={not loading} frame={loadFrame()} className="min-w-0">
            {
                if showFailed {
                    <LoadFailed
                        key="failed"
                        title="Could not load the flow line"
                        kind={failKind}
                        onRetry={retryLoad}
                        retrying={retrying}
                    />
                } elif showEmpty {
                    <EmptyFlowLine key="empty" busy={seeding} onSeed={seedLine} />
                } else {
                    <div key="line" className="flex min-w-0 flex-col gap-3">
                        {toolbarRow(False)}
                        <div className="surface flex min-w-0 flex-col overflow-hidden rounded-xl">
                            {
                                if showList {
                                    <div key="list" className="bg-card">
                                        <StepList
                                            steps={steps}
                                            colOf={listCols}
                                            selectedId={peekId}
                                            onOpen={peekStep}
                                        />
                                    </div>
                                } else {
                                    <div
                                        key="canvasrow"
                                        ref={rowRef}
                                        className="flex min-w-0 flex-col sm:flex-row"
                                    >
                                        <div
                                            className="relative min-w-0 sm:flex-1"
                                            style={{"height": canvasH}}
                                        >
                                            <div
                                                className="absolute inset-0"
                                                onPointerDown={beginDrag}
                                                onPointerMove={moveDrag}
                                                onPointerUp={endDrag}
                                                onPointerCancel={endDrag}
                                            >
                                                <FlowCanvas
                                                    steps={steps}
                                                    live={lanePose if laneMode else noMoves}
                                                    lanes={laneBands if laneMode else []}
                                                    laneOf={laneOfStep}
                                                    laneCols={laneColOf}
                                                    laneLabelW={laneLabelW()}
                                                    selectedId={peekId}
                                                    zoom={zoom}
                                                    panX={panX}
                                                    panY={panY}
                                                    stepTitles={stepTitles}
                                                    canvasRef={canvasRef}
                                                    layoutRef={layoutRef}
                                                    viewportRef={viewportRef}
                                                    onSelect={peekStep}
                                                    onCanvasClick={closePeek}
                                                />
                                            </div>
                                            {
                                                if not narrow
                                                    and not peekBeside
                                                    and len(peeked) > 0
                                                {
                                                    <div
                                                        key="peekdock"
                                                        className="absolute inset-y-0 right-0 z-40 flex w-[27.5rem] max-w-full flex-col overflow-hidden border-l shadow-lg"
                                                    >
                                                        <StepTasksPanel
                                                            className="h-full"
                                                            step={peeked[0]}
                                                            place={placeOf[peeked[0].id] if peeked[0].id in placeOf else ""}
                                                            tasks={peekTasks}
                                                            loading={peekLoading}
                                                            total={peekTotal}
                                                            hasMore={peekMore}
                                                            loadingMore={peekLoadingMore}
                                                            onMore={morePeek}
                                                            scope={peekScope}
                                                            onOpenTask={openTask}
                                                            onClose={closePeek}
                                                        />
                                                    </div>
                                                }
                                            }
                                        </div>
                                        {
                                            if peekBeside and len(peeked) > 0 {
                                                <div
                                                    key="peekside"
                                                    data-dock="step"
                                                    className="flex min-h-0 w-96 shrink-0 flex-col overflow-hidden border-l"
                                                    style={{"height": canvasH}}
                                                >
                                                    <StepTasksPanel
                                                        className="h-full"
                                                        step={peeked[0]}
                                                        place={placeOf[peeked[0].id] if peeked[0].id in placeOf else ""}
                                                        tasks={peekTasks}
                                                        loading={peekLoading}
                                                        total={peekTotal}
                                                        hasMore={peekMore}
                                                        loadingMore={peekLoadingMore}
                                                        onMore={morePeek}
                                                        scope={peekScope}
                                                        onOpenTask={openTask}
                                                        onClose={closePeek}
                                                    />
                                                </div>
                                            }
                                        }
                                    </div>
                                }
                            }
                            {
                                if not showList {
                                    <FlowKey
                                        key="legend"
                                        usedKinds={usedKinds}
                                        showBack={hasBack}
                                        issues={issues}
                                    />
                                }
                            }
                        </div>
                    </div>
                }
            }
        </Reveal>
        <Sheet
            open={narrow and len(peeked) > 0}
            onOpenChange={lambda (o: bool) {
                if not o {
                    closePeek();
                }
            }}
        >
            <SheetContent side="bottom" className="max-h-[85dvh] gap-0 p-0">
                <SheetTitle className="sr-only">
                    {peeked[0].name if len(peeked) > 0 else "Step"}
                </SheetTitle>
                <SheetDescription className="sr-only">
                        The tasks sitting on this step.
                    </SheetDescription>
                {
                    if len(peeked) > 0 {
                        <StepTasksPanel
                            key="sheetpanel"
                            className="max-h-[85dvh]"
                            step={peeked[0]}
                            place={placeOf[peeked[0].id] if peeked[0].id in placeOf else ""}
                            tasks={peekTasks}
                            loading={peekLoading}
                            total={peekTotal}
                            hasMore={peekMore}
                            loadingMore={peekLoadingMore}
                            closable={False}
                            onMore={morePeek}
                            scope={peekScope}
                            onOpenTask={openTask}
                            onClose={closePeek}
                        />
                    }
                }
            </SheetContent>
        </Sheet>
        <TaskDialog
            open={taskOpen}
            editing={True}
            form={taskForm}
            projects={activeProjects}
            members={activeMembers}
            saving={taskSaving}
            onField={setTaskField}
            onOpenChange={lambda (o: bool) { taskOpen = o; }}
            onSave={saveTask}
            onDelete={deleteTask}
            categories={taskCategories}
            columnKeys={colKeys}
            columnLabels={colLabels}
            handoffKeys={handoffKeys}
            assignees={taskAssignees}
            onToggleAssignee={toggleTaskAssignee}
            steps={steps}
            roles={roleRows}
            taskId={editTaskId}
            onLoaded={absorbDetails}
            onChecklist={replacePeekRow}
        />
    </div>;
}
