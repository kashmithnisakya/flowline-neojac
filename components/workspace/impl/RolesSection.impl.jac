impl RolesSection(
    roles: list[RoleView] = [], steps: list[StepView] = [], loading: bool = False
) -> JsxElement {
    return <SectionPanel
        section="roles"
        title="Flow line & roles"
        help="Flowline sets the flow line. Each role owns the steps listed beside it, and has an agent that wakes on them."
        count={"" if loading else str(len(roles))}
        actions={<SetByFlowline note={ROLES_NOTE} />}
        flush={True}
    >
        <Reveal ready={not loading} frame={<RolesFrame />}>
            <div key="rows">
                <RolesHeads className={"md:grid" if len(roles) > 0 else ""} />
                {
                    if len(roles) == 0 {
                        <p
                            key="empty"
                            className="px-3 py-12 text-center text-reading text-muted-foreground"
                        >
                            No roles yet. They come with the flow line, so set it up first.
                        </p>
                    }
                }
                <ul className="divide-y" data-roles="">
                    {
                        for r in roles {
                            <li key={r.id} data-role={r.name} className="px-3 py-2">
                                <RoleRow role={r} steps={steps} />
                            </li>
                        }
                    }
                </ul>
            </div>
        </Reveal>
    </SectionPanel>;
}
