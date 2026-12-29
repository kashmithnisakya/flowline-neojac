impl RoleRow(role: RoleView, steps: list[StepView]) -> JsxElement {
    owned = [x for x in steps if x.owner == role.name];
    return <div className={ROLE_GRID}>
        <div className="min-w-0">
            <div className="truncate text-ui font-medium">{role.name}</div>
            {
                if role.blurb {
                    <div
                        key="blurb"
                        className="truncate text-meta text-muted-foreground"
                    >{role.blurb}</div>
                }
            }
        </div>
        <div
            data-owns=""
            className="flex min-w-0 flex-wrap items-center gap-x-3 gap-y-1 text-meta text-muted-foreground"
        >
            {
                for s in owned {
                    <StepName
                        key={s.id}
                        name={s.name}
                        color={s.color}
                        className="text-meta"
                    />
                }
            }
            {
                if len(owned) == 0 {
                    <span key="none">Owns no step</span>
                }
            }
        </div>
        <div data-role-agent="" className="text-meta">
            {
                if role.agent_id {
                    <Link
                        key="agent"
                        to="/ai?tab=agents"
                        className="inline-flex items-center gap-2 hover:underline"
                    ><AiMark />{"Agent on" if role.agent_on else "Not started"}</Link>
                } else {
                    <span key="none" className="text-muted-foreground">No agent</span>
                }
            }
        </div>
    </div>;
}
