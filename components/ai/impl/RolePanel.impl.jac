impl lineOrder(steps: list[StepView]) -> list[StepView] {
    ordered = [s for s in steps];
    ordered.sort(key=lambda (s: StepView) { s.sort_order });
    ordered.sort(key=lambda (s: StepView) { s.x });
    return ordered;
}

impl RolePanel(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    aiEnabled: bool,
    loading: bool,
    rowsHint: int,
    tallHint: int,
    onChanged: Callable[[], any],
) -> JsxElement {
    has editId: str = "",
        editSeq: int = 0,
        editorOpen: bool = False,
        openerRef: Ref[any] = Ref(),
        rowRef: Ref[any] = Ref();

    inOrder = lineOrder(steps);
    paused = not aiEnabled and len([x for x in items if x.enabled]) > 0;
    editing = [x for x in items if x.id == editId];
    editRole = [r for r in roles if len(editing) > 0 and r.id == editing[0].role_id];
    waiting = loading and len(roles) == 0;

    def startEdit(id: str) {
        opener: any = document.activeElement;
        openerRef.current = opener;
        rowRef.current = opener.closest("tr") if opener else None;
        editId = id;
        editSeq = editSeq + 1;
        editorOpen = True;
    }
    def giveBack(e: Event) {
        dest: any = openerRef.current;
        if not dest or not dest.isConnected {
            dest = rowRef.current.querySelector("[role=switch]") if rowRef.current else None;
        }
        if dest and dest.isConnected {
            e.preventDefault();
            dest.focus();
        }
    }

    return <section className="surface bg-bg-elevated" aria-label="Responsibilities">
        <div className="flex min-h-11 items-center gap-3 border-b px-4">
            <h2 className="text-section font-semibold">Responsibilities</h2>
            {
                if paused {
                    <span key="paused" data-ai-paused="true" className="meta ml-auto text-right">
                        Paused while AI is off
                    </span>
                }
            }
        </div>
        {
            if not waiting and len(roles) == 0 {
                <p key="none" className="px-4 py-4 text-ui text-text-tertiary">
                    AI work belongs to a role.{" "}<Link
                        to="/workspace?tab=roles"
                        className="text-text-primary underline underline-offset-2"
                    >
                        Add a role
                    </Link>{" "}
                    first.
                </p>
            } else {
                <RoleRows
                    key="rows"
                    roles={roles}
                    steps={inOrder}
                    items={items}
                    waiting={waiting}
                    rowsHint={rowsHint}
                    tallHint={tallHint}
                    onEdit={startEdit}
                    onChanged={onChanged}
                />
            }
        }
        <EditResponsibility
            key={editId + ":" + str(editSeq)}
            open={editorOpen and len(editing) > 0}
            roleName={editRole[0].name if len(editRole) > 0 else ""}
            item={editing[0] if len(editing) > 0 else None}
            steps={[s for s in inOrder if len(editRole) > 0 and s.owner == editRole[0].name]}
            onOpenChange={lambda (o: bool) { editorOpen = o; }}
            onChanged={onChanged}
            onClosed={giveBack}
        />
    </section>;
}
