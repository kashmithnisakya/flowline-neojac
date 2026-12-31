impl plural(n: int, noun: str) -> str {
    return str(n) + " " + noun + ("" if n == 1 else "s");
}

impl rolesText(owning: int, total: int) -> str {
    if total == 0 {
        return "no roles yet";
    }
    return (
        str(owning)
        + " of "
        + plural(total, "role")
        + (" owns" if owning == 1 else " own")
        + " a step"
    );
}

impl FlowFacts(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    roleTotal: int = 0,
) -> JsxElement {
    summary = (
        plural(steps, "step")
        + ", "
        + plural(transitions, "arrow")
        + ", "
        + rolesText(roles, roleTotal)
    );
    return <span data-facts="" className="inline-flex min-w-0 items-center gap-2">
        <span className="truncate font-medium text-text-secondary">{lineName}</span>
        <span className="whitespace-nowrap text-text-tertiary">{summary}</span>
    </span>;
}
