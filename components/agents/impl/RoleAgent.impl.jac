impl RoleAgent(runner: str, trouble: str) -> JsxElement {
    return <p
        data-role-agent={runner}
        data-role-trouble={trouble or None}
        className="flex flex-wrap items-center gap-x-2 text-meta text-text-secondary"
    >
        {"Runs on " + codingAgent(runner) + ("." if trouble else "")}
        {
            if trouble {
                <span
                    key="trouble"
                    className="inline-flex items-center gap-1 text-text-primary"
                >
                    <WarnIcon size={14} className="shrink-0 text-warning" />
                    {trouble}
                </span>
            }
        }
    </p>;
}
