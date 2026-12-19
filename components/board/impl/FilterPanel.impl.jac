impl facetOf(
    key: str,
    label: str,
    value: str,
    options: list[list[str]],
    onChange: any,
    col: int,
    tally: any,
    spare: list[str] = [],
) -> dict[str, any] {
    rows = options;
    if value != "All" and value not in [o[0] for o in options] + spare {
        rows = options + [[value, value]];
    }
    return {
        "key": key,
        "label": label,
        "value": value,
        "options": rows,
        "rest": [[v, v] for v in spare],
        "onChange": onChange,
        "col": col,
        "counts": tally(key, [o[0] for o in rows]) if tally else [0 for o in rows],
        "restCounts": tally(key, spare) if tally else [0 for v in spare],
    };
}

impl FilterPanel(
    facets: list[dict[str, any]], narrow: bool = False, children: any = None
) -> JsxElement {
    groups: list[list[int]] = [[0, 2], [1]] if narrow else [[0], [1], [2]];
    cols: list[list[dict[str, any]]] = [];
    for group in groups {
        col = [f for f in facets if f["col"] in group];
        if len(col) > 0 {
            cols.append(col);
        }
    }
    last = cols[len(cols) - 1][0]["key"] if len(cols) > 0 else "";
    return <div className={"flex items-start " + ("gap-2" if narrow else "gap-3")}>
        {
            for col in cols {
                <div
                    key={col[0]["key"]}
                    className={"flex min-w-0 flex-col " + ("flex-1 gap-4" if narrow else "max-h-[min(30rem,60vh)] w-52 gap-3 overflow-y-auto")}
                >
                    {
                        for f in col {
                            <FacetList key={f["key"]} facet={f} />
                        }
                    }
                    {
                        if children and col[0]["key"] == last {
                            <div key="more">{children}</div>
                        }
                    }
                </div>
            }
        }
    </div>;
}
