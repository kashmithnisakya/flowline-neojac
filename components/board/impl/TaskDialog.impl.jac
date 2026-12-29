impl docksBeside -> bool {
    main: any = document.querySelector("main");
    return bool(main) and float(main.getBoundingClientRect().width) >= float(DOCK_MIN);
}

impl TaskDialog(
    open: bool,
    editing: bool,
    form: dict[str, str],
    projects: list[Project],
    saving: bool,
    onField: Callable[[str, str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    onDelete: Callable[[], any],
    categories: list[str] = [],
    columnKeys: list[str] = [],
    columnLabels: list[str] = [],
    handoffKeys: list[str] = [],
    repos: list[RepoView] = [],
    ghConnected: bool = False,
    ghIssueNumber: int = 0,
    onCreateIssue: Callable[[str], any] = None,
    steps: list[StepView] = [],
    roles: list[RoleView] = [],
    family: list[TaskRow] = [],
    familyTotal: int = 0,
    familyDone: int = 0,
    parentTaskId: str = "",
    parentLabel: str = "",
    onOpenTask: Callable[[str], any] = None,
    taskId: str = "",
    onLoaded: Callable[[TaskView], any] = None,
    onChecklist: Callable[[TaskView], any] = None,
    onMove: Callable[[str], any] = None,
    createdAt: str = "",
    historyKey: str = "",
    prState: str = "",
    beside: bool = False,
    onDock: Callable[[bool], any] = None,
    switchLabel: str = "",
    onSwitch: Callable[[bool], any] = None,
    onStay: Callable[[], any] = None,
    savedForm: dict[str, str] = None,
) -> JsxElement {
    has repoChoice: str = "",
        notesEditing: bool = False,
        pendingAction: str = "",
        closing: bool = False,
        confirmOpen: bool = False,
        askRef: Ref[any] = Ref(),
        moveOpen: bool = False,
        rightPx: int = 0,
        mainW: int = 0,
        checklist: list[dict[str, any]] = [],
        detailsFor: str = "",
        failedFor: str = "",
        loadRef: Ref[any] = Ref(),
        revealed: list[str] = [],
        baseRef: Ref[any] = Ref(),
        baseNotesRef: Ref[any] = Ref(),
        projectOpen: bool = False,
        projectAsks: int = 0;
    async def loadDetails(tid: str) {
        loadRef.current = tid;
        view: any = None;
        try {
            result = await (root spawn GetTask(task_id=tid));
            view = result.reports[0] if result.reports else None;
        } except Exception as e {
            view = None;
        }
        if loadRef.current != tid {
            return;
        }
        if not view {
            failedFor = tid;
            return;
        }
        checklist = [
            {"id": c.id, "text": c.text, "done": c.done}
            for c in view.checklist
        ];
        baseNotesRef.current = view.notes;
        if onLoaded {
            launch(onLoaded(view));
        }
        detailsFor = tid;
    }
    def absorbChecklist(view: TaskView) {
        checklist = [
            {"id": c.id, "text": c.text, "done": c.done}
            for c in view.checklist
        ];
        if onChecklist {
            launch(onChecklist(view));
        }
    }
    async def refreshRow(tid: str) {
        try {
            result = await (root spawn GetTask(task_id=tid));
            if result.reports and onChecklist {
                launch(onChecklist(result.reports[0]));
            }
        } except Exception as e {
            return;
        }
    }

    def placeSheet {
        w: any = window;
        main: any = document.querySelector("main");
        inset = 0;
        room = 0;
        if main {
            rect: any = main.getBoundingClientRect();
            room = int(rect.width);
            if int(w.innerWidth) >= 640 {
                inset = int(document.documentElement.clientWidth - rect.right);
            }
        }
        right = inset if inset > 0 else 0;
        if right != rightPx {
            rightPx = right;
        }
        if room != mainW {
            mainW = room;
        }
    }
    dockedNow = beside and docksBeside();

    useEffect(
        lambda -> any {
            w: any = window;
            onResize: any = lambda { placeSheet(); };
            watch: any = None;
            main: any = document.querySelector("main");
            if open {
                w.addEventListener("resize", onResize);
                if main and w.ResizeObserver {
                    watch = new(w.ResizeObserver, onResize);
                    watch.observe(main);
                }
            }
            return lambda {
                w.removeEventListener("resize", onResize);
                if watch {
                    watch.disconnect();
                }
            };
        },
        [open],
    );
    useLayoutEffect(
        lambda {
            if onDock {
                launch(onDock(open and dockedNow));
            }
        },
        [open, dockedNow],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if open {
                timer = window.setTimeout(
                    lambda {
                        active: any = document.activeElement;
                        box: any = document.querySelector("[data-task-sheet]");
                        if switchLabel or closing {
                            btn: any = document.querySelector(
                                "[data-switch-save]:not(:disabled)"
                            )
                                or document.querySelector("[data-switch-stay]");
                            if btn {
                                btn.focus({"preventScroll": True});
                            }
                        } elif box and (not active or active == document.body) {
                            box.focus({"preventScroll": True});
                        }
                    },
                    30,
                );
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [switchLabel, closing],
    );

    async can with (open, taskId, editing) entry {
        notesEditing = False;
        closing = False;
        confirmOpen = False;
        askRef.current = "";
        moveOpen = False;
        checklist = [];
        detailsFor = "";
        failedFor = "";
        loadRef.current = "";
        revealed = [];
        projectOpen = False;
        projectAsks = 0;
        baseRef.current = {**form};
        baseNotesRef.current = form["notes"];
        if open {
            w: any = window;
            placeSheet();
            if not editing {
                w.setTimeout(
                    lambda {
                        field: any = document.querySelector("[data-task-title]");
                        if field {
                            field.focus();
                        }
                    },
                    30,
                );
            }
            if editing and taskId {
                await loadDetails(taskId);
            }
        }
    }

    hasNotes = bool(form["notes"] and form["notes"].strip());
    selectedProject = form["project"];
    hasProject = bool(selectedProject);
    projectNamed = [p.name for p in projects if jid(p) == selectedProject];
    projectName = projectNamed[0] if len(projectNamed) > 0 else "";
    projectRepos = [r for r in repos if hasProject and r.project_id == selectedProject];
    chosenRepo = "";
    if len(projectRepos) == 1 {
        chosenRepo = projectRepos[0].id;
    } else {
        for r in projectRepos {
            if r.id == repoChoice {
                chosenRepo = r.id;
            }
        }
    }
    canCreateIssue = ghConnected and ghIssueNumber == 0 and len(projectRepos) > 0;
    detailsShown = not (editing and taskId) or detailsFor == taskId;
    detailsFailed = not detailsShown and failedFor == taskId;
    prOk = not form["pr"].strip() or is_pr_link(form["pr"]);
    canSave = (
        not saving
        and bool(form["title"].strip())
        and hasProject
        and detailsShown
        and prOk
    );
    colors: list[str] = [];
    for k in columnKeys {
        found = LEGACY_COLOR[k] if k in LEGACY_COLOR else "slate";
        for s in steps {
            if s.id == k {
                found = s.color;
            }
        }
        colors.append(found);
    }
    hereKey = form["status"];
    hereIdx = -1;
    for (i, k) in enumerate(columnKeys) {
        if k == hereKey {
            hereIdx = i;
        }
    }
    route = routeFrom(hereKey, columnKeys, steps);
    prevIdx = -1;
    nextIdx = -1;
    if len(route["back"]) > 0 {
        for (i, k) in enumerate(columnKeys) {
            if k == route["back"][0] {
                prevIdx = i;
            }
        }
    }
    if len(route["next"]) > 0 {
        for (i, k) in enumerate(columnKeys) {
            if k == route["next"][0] {
                nextIdx = i;
            }
        }
    }
    hereLabel = columnLabels[hereIdx]
        if hereIdx >= 0 and hereIdx < len(columnLabels)
        else "";
    hereColor = colors[hereIdx] if hereIdx >= 0 else "slate";
    hereStep: list[StepView] = [s for s in steps if s.id == hereKey];
    whereLine = "";
    hereOwner = "";
    if len(hereStep) > 0 {
        hereOwner = (hereStep[0].owner or "").strip();
        whereLine = "step " + str(hereIdx + 1) + " of " + str(len(columnKeys));
        if hereOwner {
            whereLine = whereLine + " · " + hereOwner;
        }
    }
    hereKind = hereStep[0].kind
        if len(hereStep) > 0
        else (STATUS_KIND[hereKey] if hereKey in STATUS_KIND else "");
    showReviewBy = hereKey in handoffKeys and hereKind == "handoff";
    hereDone = len(hereStep) > 0 and hereStep[0].kind == "done";
    lateBy = 0
        if hereDone or len(form["due_date"]) < 10
        else 0 - daysUntil(form["due_date"], todayIso());
    datesCrossed = bool(
        form["start_date"]
            and form["due_date"]
            and form["start_date"] > form["due_date"],
    );
    def showsField(key: str) -> bool {
        return key in revealed
            or (key != "project" and bool(str(form[key] or "").strip()));
    }
    def isDirty -> bool {
        base: any = savedForm or baseRef.current;
        if not base {
            return False;
        }
        for k in DIRTY_KEYS {
            was = baseNotesRef.current if k == "notes" and not savedForm else base[k];
            if str(form[k] or "") != str(was or "") {
                return True;
            }
        }
        return not onMove and form["status"] != base["status"];
    }

    def reveal(key: str) {
        revealed = revealed + [key];
    }
    useEffect(
        lambda {
            if projectAsks > 0 {
                projectOpen = True;
            }
        },
        [projectAsks],
    );

    def pickStep(key: str) {
        if onMove {
            launch(onMove(key));
        } else {
            launch(onField("status", key));
        }
    }

    def save {
        if canSave {
            pendingAction = "save";
            launch(onSave());
        }
    }
    def onSheetKey(e: KeyboardEvent) {
        t: any = e.target;
        box: any = e.currentTarget;
        tag = str(t.tagName or "").lower() if t else "";
        typing = tag == "input"
            or tag == "textarea"
            or tag == "select"
            or bool(t and t.isContentEditable);
        inside = bool(box and t and box.contains(t));
        widget = bool(t and t.closest(WIDGET_ROLES));
        popup = bool(document.querySelector("[role=listbox], [role=menu]"));
        if (e.key == "m" or e.key == "M")
            and editing
            and inside
            and not typing
            and not widget
            and not popup
            and not e.defaultPrevented
            and not e.metaKey
            and not e.ctrlKey
            and not e.altKey
            and len(columnKeys) > 0
        {
            e.preventDefault();
            moveOpen = True;
        }
    }
    def openAsked(e: any) {
        if askRef.current == "delete" {
            askRef.current = "";
            window.setTimeout(lambda { confirmOpen = True; }, 0);
        } elif askRef.current == "project" {
            askRef.current = "";
            if "project" not in revealed {
                reveal("project");
            }
            projectAsks = projectAsks + 1;
        }
    }
    def closeAsk(o: bool) {
        confirmOpen = o;
        if not o {
            window.setTimeout(
                lambda {
                    menuButton: any = document.querySelector(
                        "[data-task-sheet] [data-sheet-more]"
                    );
                    if menuButton {
                        menuButton.focus({"preventScroll": True});
                    }
                },
                0,
            );
        }
    }
    def returnFocus(e: Event) {
        card: any = None;
        if taskId {
            card = document.querySelector(
                '[data-task-open="' + taskId + '"], [data-task-card="' + taskId + '"]'
            );
        }
        if card {
            e.preventDefault();
            card.focus({"preventScroll": True});
        }
    }
    def requestClose {
        if isDirty() {
            closing = True;
        } else {
            onOpenChange(False);
        }
    }
    def keepOnOutsideEscape(e: any) {
        if switchLabel {
            e.preventDefault();
            if onStay {
                launch(onStay());
            }
            return;
        }
        if closing {
            e.preventDefault();
            closing = False;
            return;
        }
        active: any = document.activeElement;
        sheet: any = document.querySelector("[data-task-sheet]");
        tag = str(active.tagName or "").lower() if active else "";
        if active and active.closest("[data-checklist-new], [data-checklist-rename]") {
            e.preventDefault();
        } elif (tag == "input" or tag == "textarea")
            and sheet
            and not sheet.contains(active)
        {
            e.preventDefault();
        } elif isDirty() {
            e.preventDefault();
            closing = True;
        }
    }

    return <Sheet open={open} onOpenChange={onOpenChange} modal={not dockedNow}>
        <SheetContent
            side="right"
            data-task-sheet="true"
            data-beside={"true" if dockedNow else "false"}
            aria-modal={"false" if dockedNow else "true"}
            showCloseButton={False}
            className={"gap-0 bg-bg-elevated p-0 text-text-primary outline-none data-[side=right]:w-full " + ("data-[side=right]:sm:max-w-(--task-pane)" if dockedNow else "data-[side=right]:sm:max-w-[480px]")}
            style={{"right": str(rightPx) + "px"}}
            onOpenAutoFocus={lambda (e: Event) {
                e.preventDefault();
                box: any = e.target;
                if editing and box {
                    box.focus({"preventScroll": True});
                }
            }}
            onCloseAutoFocus={returnFocus}
            onEscapeKeyDown={keepOnOutsideEscape}
            onInteractOutside={lambda (e: any) { e.preventDefault(); }}
            onKeyDown={onSheetKey}
        >
            <SheetHead
                prevLabel={columnLabels[prevIdx] if prevIdx >= 0 else ""}
                hereLabel={hereLabel}
                hereColor={hereColor}
                nextLabel={columnLabels[nextIdx] if nextIdx >= 0 else ""}
                moveOpen={moveOpen}
                onMoveOpen={lambda (o: bool) { moveOpen = o; }}
                hereKey={hereKey}
                columnKeys={columnKeys}
                columnLabels={columnLabels}
                colors={colors}
                steps={steps}
                onPick={pickStep}
                deleting={saving and pendingAction == "delete"}
                saving={saving}
                onDelete={lambda { askRef.current = "delete"; }}
                onProject={lambda { askRef.current = "project"; }}
                onMenuClosed={openAsked}
                onClose={requestClose}
            />
            <div className="min-h-0 flex-1 overflow-y-auto">
                <div className="grid grid-cols-[minmax(0,1fr)] gap-4 px-4 pt-4 pb-6">
                    <div className="grid gap-0.5">
                        <SheetTitle className="sr-only">Edit task</SheetTitle>
                        <SheetDescription className="sr-only">
                            {"The task's properties, notes and history."}
                        </SheetDescription>
                        <GrowText
                            data-task-title="true"
                            aria-label="Title"
                            placeholder="What needs doing?"
                            className="-mx-2 w-[calc(100%+1rem)]! max-lg:min-h-11 rounded-md px-2 py-1 text-page font-semibold tracking-[-0.015em] text-foreground hover:bg-bg-hover focus:bg-transparent"
                            value={form["title"]}
                            onChange={lambda (e: any) { onField("title", e.target.value.replace("\n", " ")) }}
                            onKeyDown={lambda (e: any) {
                                if e.key == "Enter" and not getattr(e.nativeEvent, "isComposing", False) {
                                    e.preventDefault();
                                    save();
                                }
                            }}
                        />
                    </div>
                    <div className="grid gap-2">
                        <dl className="grid grid-cols-[minmax(0,1fr)] gap-y-px">
                            <PropRow label="Step">
                                <Select
                                    value={hereKey}
                                    onValueChange={lambda (v: str) { onField("status", v) }}
                                >
                                    <SelectTrigger
                                        className={GHOST_SELECT + " justify-start"}
                                        aria-label="Step"
                                        title={whereLine or None}
                                    >
                                        <SelectValue placeholder="Pick a step" />
                                        {
                                            if hereOwner {
                                                <span
                                                    key="owner"
                                                    className="min-w-0 truncate"
                                                >{"· " + hereOwner}</span>
                                            }
                                        }
                                    </SelectTrigger>
                                    <SelectContent>
                                        {
                                            for (si, ck) in enumerate(columnKeys) {
                                                <SelectItem key={ck} value={ck}>
                                                    <StepName
                                                        name={columnLabels[si]}
                                                        color={colors[si]}
                                                    />
                                                </SelectItem>
                                            }
                                        }
                                    </SelectContent>
                                </Select>
                            </PropRow>
                            {
                                if showReviewBy {
                                    <PropRow key="reviewby" label="Review by">
                                        <DatePicker
                                            value={form["review_due"]}
                                            clearable={True}
                                            className={GHOST_DATE + (" text-subtle!" if not form["review_due"] else "")}
                                            onChange={lambda (d: str) { onField("review_due", d) }}
                                        />
                                    </PropRow>
                                }
                            }
                            <PropRow label="Due" top={datesCrossed}>
                                <div className="flex min-w-0 items-center">
                                    <DatePicker
                                        value={form["due_date"]}
                                        clearable={True}
                                        className={GHOST_DATE + (" text-subtle!" if not form["due_date"] else "") + (" w-auto! pr-1! text-destructive!" if lateBy > 0 else "")}
                                        onChange={lambda (d: str) { onField("due_date", d) }}
                                    />
                                    {
                                        if lateBy > 0 {
                                            <span
                                                key="late"
                                                data-sheet-late="true"
                                                className="flex min-w-0 items-center gap-1 text-ui text-destructive"
                                            >
                                                <ClockIcon />
                                                <span className="truncate">
                                                    {str(lateBy)
                                                        + (
                                                            " day late"
                                                                if lateBy == 1
                                                                else " days late"
                                                        )}
                                                </span>
                                            </span>
                                        }
                                    }
                                </div>
                                {
                                    if datesCrossed {
                                        <p
                                            key="order"
                                            className="px-2 pb-1 text-meta text-destructive"
                                        >
                                            Due before it starts.
                                        </p>
                                    }
                                }
                            </PropRow>
                            <PropRow label="Priority">
                                <Select
                                    value={form["priority"]}
                                    onValueChange={lambda (v: str) { onField("priority", v) }}
                                >
                                    <SelectTrigger
                                        className={GHOST_SELECT}
                                        aria-label="Priority"
                                    >
                                        <SelectValue placeholder="Priority" />
                                    </SelectTrigger>
                                    <SelectContent>
                                        {
                                            for p in PRIORITIES {
                                                <SelectItem key={p} value={p}>
                                                    <span
                                                        className="inline-flex items-center gap-2"
                                                    >
                                                        {
                                                            if p == "High" {
                                                                <PriorityIcon
                                                                    key="flag"
                                                                    priority="High"
                                                                />
                                                            }
                                                        }
                                                        {p}
                                                    </span>
                                                </SelectItem>
                                            }
                                        }
                                    </SelectContent>
                                </Select>
                            </PropRow>
                            {
                                if showsField("start_date") {
                                    <PropRow key="start" label="Start date">
                                        <DatePicker
                                            value={form["start_date"]}
                                            clearable={True}
                                            className={GHOST_DATE + (" text-subtle!" if not form["start_date"] else "")}
                                            onChange={lambda (d: str) { onField("start_date", d) }}
                                        />
                                    </PropRow>
                                }
                            }
                            {
                                if showsField("estimate") {
                                    <PropRow key="estimate" label="Estimate">
                                        <Input
                                            id="task-estimate"
                                            type="number"
                                            min="0"
                                            step="0.5"
                                            aria-label="Estimate"
                                            className={GHOST_INPUT + " num"}
                                            placeholder="Points or hours"
                                            value={form["estimate"]}
                                            onChange={lambda (e: any) { onField("estimate", e.target.value) }}
                                        />
                                    </PropRow>
                                }
                            }
                            {
                                if showsField("category") {
                                    <PropRow key="category" label="Category">
                                        <Input
                                            id="task-category"
                                            list="flowline-categories"
                                            aria-label="Category"
                                            className={GHOST_INPUT}
                                            placeholder="Type or pick"
                                            value={form["category"]}
                                            onChange={lambda (e: any) { onField("category", e.target.value) }}
                                        />
                                        <datalist id="flowline-categories">
                                            {
                                                for c in categories {
                                                    <option key={c} value={c} />
                                                }
                                            }
                                        </datalist>
                                    </PropRow>
                                }
                            }
                            {
                                if showsField("tags") {
                                    <PropRow key="tags" label="Tags">
                                        <Input
                                            id="task-tags"
                                            aria-label="Tags"
                                            className={GHOST_INPUT}
                                            placeholder="Comma-separated, e.g. bug, payments"
                                            value={form["tags"]}
                                            onChange={lambda (e: any) { onField("tags", e.target.value) }}
                                        />
                                    </PropRow>
                                }
                            }
                            {
                                if showsField("pr") {
                                    <LinkRow
                                        key="pr"
                                        label="Pull request"
                                        aria="Pull request link"
                                        placeholder="Paste a pull request link"
                                        value={form["pr"]}
                                        state={prState}
                                        error={"" if prOk else BAD_PR}
                                        onChange={lambda (v: str) { onField("pr", v) }}
                                    />
                                }
                            }
                            {
                                if showsField("issue") {
                                    <LinkRow
                                        key="issue"
                                        label="Issue"
                                        aria="GitHub issue link"
                                        placeholder="Paste a GitHub issue link"
                                        value={form["issue"]}
                                        onChange={lambda (v: str) { onField("issue", v) }}
                                    />
                                }
                            }
                            {
                                if canCreateIssue and showsField("issue") {
                                    <IssueMaker
                                        key="ghissue"
                                        repos={projectRepos}
                                        choice={repoChoice}
                                        chosen={chosenRepo}
                                        busy={saving and pendingAction == "issue"}
                                        disabled={saving}
                                        onChoice={lambda (v: str) { repoChoice = v; }}
                                        onCreate={lambda {
                                            if onCreateIssue and chosenRepo {
                                                pendingAction = "issue";
                                                launch(onCreateIssue(chosenRepo));
                                            }
                                        }}
                                    />
                                }
                            }
                            {
                                if showsField("project") {
                                    <PropRow key="project" label="Project">
                                        <Select
                                            value={form["project"]}
                                            open={projectOpen}
                                            onOpenChange={lambda (o: bool) { projectOpen = o; }}
                                            onValueChange={lambda (v: str) { onField("project", v) }}
                                        >
                                            <SelectTrigger
                                                data-sheet-project="true"
                                                className={GHOST_SELECT + ("" if hasProject else " text-subtle")}
                                                aria-label="Project"
                                                title={projectName or None}
                                            >
                                                <SelectValue
                                                    placeholder="Pick a project"
                                                >
                                                    <span className="min-w-0 truncate">
                                                        {projectName}
                                                    </span>
                                                </SelectValue>
                                            </SelectTrigger>
                                            <SelectContent>
                                                {
                                                    for proj in projects {
                                                        <SelectItem
                                                            key={jid(proj)}
                                                            value={jid(proj)}
                                                        >{proj.name}</SelectItem>
                                                    }
                                                }
                                            </SelectContent>
                                        </Select>
                                    </PropRow>
                                }
                            }
                        </dl>
                        <AddFields
                            labels={[f for f in OPTIONAL_FIELDS if not showsField(f[0])]}
                            onReveal={reveal}
                        />
                    </div>
                    {
                        if taskId {
                            <AgentRuns
                                key={"runs-" + taskId}
                                taskId={taskId}
                                refreshKey={historyKey}
                                onSettled={lambda { refreshRow(taskId) }}
                            />
                        }
                    }
                    <SheetNotes
                        notes={form["notes"]}
                        hasNotes={hasNotes}
                        editing={notesEditing}
                        shown={detailsShown}
                        failed={detailsFailed}
                        onEdit={lambda (v: bool) { notesEditing = v; }}
                        onChange={lambda (v: str) { onField("notes", v) }}
                        onRetry={lambda {
                            failedFor = "";
                            launch(loadDetails(taskId));
                        }}
                    />
                    {
                        if familyTotal > 0 {
                            <SheetFamily
                                key="family"
                                family={family}
                                total={familyTotal}
                                done={familyDone}
                                keys={columnKeys}
                                labels={columnLabels}
                                onOpen={onOpenTask}
                            />
                        }
                    }
                    {
                        if parentTaskId {
                            <button
                                key="parentlink"
                                type="button"
                                className="-mt-2 flex w-full items-center gap-2 rounded-md px-1 py-1 text-left text-ui text-muted-foreground hover:bg-accent hover:text-foreground"
                                title={"Open the parent issue " + parentLabel}
                                onClick={lambda {
                                    if onOpenTask {
                                        launch(onOpenTask(parentTaskId));
                                    }
                                }}
                            >
                                <span className="flex-none">Part of</span>
                                <span
                                    className="min-w-0 flex-1 truncate text-foreground"
                                >{parentLabel}</span>
                            </button>
                        }
                    }
                    {
                        if taskId and detailsShown {
                            <ChecklistEditor
                                key={"checklist-" + taskId}
                                taskId={taskId}
                                items={checklist}
                                onChange={absorbChecklist}
                            />
                        }
                    }
                    {
                        if taskId {
                            <TravelLog
                                key={"travel-" + taskId}
                                taskId={taskId}
                                since={createdAt}
                                refreshKey={historyKey}
                            />
                        }
                    }
                </div>
            </div>
            {
                if switchLabel or closing or isDirty() {
                    <SheetFooter
                        key="foot"
                        switchLabel={switchLabel}
                        closing={closing}
                        canSave={canSave}
                        saving={saving and pendingAction == "save"}
                        onSwitch={lambda (keep: bool) {
                            if not switchLabel {
                                if keep {
                                    save();
                                } else {
                                    onOpenChange(False);
                                }
                                return;
                            }
                            pendingAction = "save" if keep else "";
                            if onSwitch {
                                launch(onSwitch(keep));
                            }
                        }}
                        onStay={lambda {
                            if switchLabel and onStay {
                                launch(onStay());
                            } else {
                                closing = False;
                            }
                        }}
                        onDiscard={lambda { onOpenChange(False) }}
                        onSave={save}
                    />
                }
            }
        </SheetContent>
        <DeleteTaskDialog
            open={confirmOpen and open}
            title={form["title"]}
            hasIssue={ghIssueNumber > 0 or bool(str(form["issue"] or "").strip())}
            busy={saving and pendingAction == "delete"}
            onConfirm={lambda {
                pendingAction = "delete";
                launch(onDelete());
            }}
            onOpenChange={closeAsk}
        />
    </Sheet>;
}
