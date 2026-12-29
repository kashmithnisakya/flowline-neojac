impl share(part: int, whole: int) -> str {
    return str(part * 100.0 / whole) + "%" if whole > 0 else "0%";
}

impl ProjectRow(row: dict[str, any]) -> JsxElement {
    return <li className="col-span-3 grid grid-cols-subgrid items-center text-ui">
        <span className="truncate" title={row["name"]}>{row["name"]}</span>
        <span
            className="flex h-2 gap-0.5 overflow-hidden rounded-full bg-muted"
            role="img"
            aria-label={row["name"] + ": " + str(row["done"]) + " done, " + str(row["open"]) + " open, " + str(row["alarm"]) + " overdue or blocked"}
        >
            {
                for p in PARTS {
                    if row[p[0]] > 0 {
                        <span
                            key={p[0]}
                            className="block h-full"
                            style={{"width": share(row[p[0]], row["total"]), "background": p[1]}}
                        />
                    }
                }
            }
        </span>
        <span className="num min-w-12 text-right text-meta text-muted-foreground">
            {(str(row["done"]) + " of " + str(row["total"]))
                if row["total"] > 0
                else "no tasks"}
        </span>
    </li>;
}

impl ProjectLegend -> JsxElement {
    return <div
        className="mt-4 flex flex-wrap gap-x-4 gap-y-1 text-meta text-muted-foreground"
    >
        {
            for p in PARTS {
                <span key={p[0]} className="inline-flex items-center gap-2">
                    <span
                        className="inline-block size-2 rounded-full"
                        style={{"background": p[1]}}
                        aria-hidden="true"
                    />
                    {p[2]}
                </span>
            }
        }
    </div>;
}
