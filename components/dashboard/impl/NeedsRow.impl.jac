impl NeedsRow(row: dict[str, any]) -> JsxElement {
    step: dict[str, str] = row["step"];
    lead = ", ".join([part for part in [row["meta"], step["name"]] if part]);
    return <li className="border-b border-border-subtle last:border-b-0">
        <Link
            to={"/board?task=" + row["id"]}
            className="grid min-h-11 grid-cols-[14px_minmax(0,1fr)_minmax(52px,auto)] items-center gap-x-3 px-4 py-2 transition-colors hover:bg-bg-hover"
        >
            <StepIcon color={step["color"]} kind={step["kind"]} />
            <span className="min-w-0">
                <span className="block truncate text-ui font-medium">
                    {row["title"]}
                </span>
                <span className="meta block truncate">
                    {lead}
                    {" · " if lead and row["note"] else ""}
                    <span className={"text-warning" if row["noteWarn"] else ""}>
                        {row["note"]}
                    </span>
                </span>
            </span>
            <time
                className={"num flex items-center justify-end gap-1 text-meta whitespace-nowrap " + ("text-danger" if row["late"] else "text-text-tertiary")}
            >
                {
                    if row["late"] {
                        <ClockIcon key="late" />
                    }
                }
                {row["time"]}
            </time>
        </Link>
    </li>;
}
