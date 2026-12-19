impl askedRole -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    return str(params.get("role") or "");
}

impl RoleRows(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    waiting: bool,
    rowsHint: int,
    tallHint: int,
    onEdit: Callable[[str], any],
    onChanged: Callable[[], any],
) -> JsxElement {
    has pick: str = "",
        asked: str = askedRole(),
        landed: Ref[any] = Ref();

    def ownedBy(name: str) -> list[StepView] {
        return [s for s in steps if s.owner == name];
    }
    def heldBy(roleId: str) -> list[ResponsibilityView] {
        return [x for x in items if x.role_id == roleId];
    }
    owners = [r for r in roles if len(ownedBy(r.name)) > 0];
    others = [r for r in roles if len(ownedBy(r.name)) == 0];
    holding = [r for r in others if len(heldBy(r.id)) > 0];
    shown = pick == "open" or (pick == "" and (asked != "" or len(holding) > 0));

    def bringAsked {
        landed.current = True;
        w: any = window;
        row: any = document.querySelector("[data-role=\"" + w.CSS.escape(asked) + "\"]");
        if row {
            row.scrollIntoView({"block": "center"});
        }
    }
    useEffect(
        lambda -> any {
            timer: any = 0;
            if asked and not landed.current and len(roles) > 0 {
                timer = window.setTimeout(lambda { bringAsked(); }, 0);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [roles],
    );

    def line(r: RoleView) -> JsxElement {
        return <RoleLine
            key={r.id}
            role={r}
            owned={ownedBy(r.name)}
            held={heldBy(r.id)}
            onEdit={onEdit}
            onChanged={onChanged}
        />;
    }

    return <RoleTable waiting={waiting} rowsHint={rowsHint} tallHint={tallHint}>
        {[line(r) for r in owners]}
        {
            if len(others) > 0 {
                <MoreRoles
                    key="more"
                    count={len(others)}
                    others={len(owners)}
                    shown={shown}
                    span={2 + len(AI_RESPONSIBILITIES)}
                    onShow={lambda (v: bool) { pick = "open" if v else "shut"; }}
                />
            }
        }
        {[line(r) for r in (others if shown else [])]}
    </RoleTable>;
}
