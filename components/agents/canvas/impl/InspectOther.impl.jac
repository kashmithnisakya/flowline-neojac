impl InspectOther(
    kind: str, expr: str, who: str, roles: list[RoleView], onCfg: Callable[[str, str], any]
) -> JsxElement {
    if kind == "condition" {
        return <div className="grid gap-2">
            <Label htmlFor="insp-expr">Expression</Label>
            <Input
                id="insp-expr"
                value={expr}
                onChange={lambda (e: any) { onCfg("expr", e.target.value) }}
            />
            <p className="meta">For example: findings.blocking &gt; 0</p>
        </div>;
    }
    return <div className="grid gap-2">
        <Label htmlFor="insp-who">Who approves</Label>
        <PickMenu
            id="insp-who"
            value={who}
            options={[[r.id, r.name] for r in roles]}
            placeholder="Pick a role"
            onPick={lambda (picked: str) { onCfg("who", picked) }}
        />
        <p className="meta">
                Nothing after this node runs until a person with this role applies it.
            </p>
    </div>;
}
