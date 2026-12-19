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

impl FlowTitle(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    roleTotal: int = 0,
    pending: bool = False,
) -> JsxElement {
    summary = (
        plural(steps, "step")
        + ", "
        + plural(transitions, "arrow")
        + ", "
        + rolesText(roles, roleTotal)
    );
    if pending {
        return <Skeleton className="h-3 w-52" />;
    }
    return <span className="flex min-w-0 items-center gap-1.5 text-meta">
        <span className="truncate font-medium text-text-secondary">{lineName}</span>
        <span className="meta whitespace-nowrap">{summary}</span>
    </span>;
}
