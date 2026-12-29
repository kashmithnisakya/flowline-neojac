impl DayChart(days: list[dict[str, any]]) -> JsxElement {
    has hover: int = -1;

    n = len(days);
    peak = 0;
    for d in days {
        if not d["future"] and d["value"] > peak {
            peak = d["value"];
        }
    }
    top = peak if peak > 0 else 1;
    return <div className="mt-4 flex flex-1 flex-col justify-end">
        <div
            className="relative flex min-h-20 max-h-44 flex-1 gap-2 pt-6"
            onMouseLeave={lambda { hover = -1; }}
        >
            {
                for (i, d) in enumerate(days) {
                    <div
                        key={d["name"]}
                        tabIndex={-1 if d["future"] else 0}
                        className="flex h-full min-w-0 flex-1 flex-col justify-end rounded-sm focus-visible:outline-offset-2"
                        aria-label={d["name"] + (": still ahead" if d["future"] else ": " + str(d["value"]) + " moved to Done")}
                        onMouseEnter={lambda { hover = -1 if d["future"] else i; }}
                        onFocus={lambda { hover = i; }}
                        onBlur={lambda { hover = -1; }}
                        data-day={d["label"]}
                    >
                        {
                            if not d["future"] and d["value"] > 0 {
                                <span
                                    key="val"
                                    className="num mb-1 shrink-0 text-center text-meta text-text-secondary"
                                >{str(d["value"])}</span>
                            }
                        }
                        <div
                            className={"mx-auto w-full max-w-12 shrink-0 rounded-sm " + ("border border-input " if d["future"] else ("bg-bg-surface " if d["value"] == 0 else "")) + ("outline-[1.5px] outline-offset-1 outline-text-primary outline-solid" if d["today"] else "") + (" opacity-80" if i == hover else "")}
                            style={{"height": "max(6px, " + str(d["value"] * 100.0 / top) + "%)" if d["value"] > 0 and not d["future"] else "6px", "background": DONE_COLOR if d["value"] > 0 and not d["future"] else None}}
                        />
                    </div>
                }
            }
            {
                if hover >= 0 and hover < n {
                    <ChartTip
                        key="tip"
                        week={days[hover]["name"]}
                        prefix=""
                        i={hover}
                        n={n}
                        rows={[{"color": DONE_COLOR, "bar": True, "value": days[hover]["value"], "label": "moved to Done"}]}
                    />
                }
            }
        </div>
        <div
            className="mt-2 flex gap-2 text-meta text-text-tertiary"
            aria-hidden="true"
        >
            {
                for d in days {
                    <span
                        key={d["name"]}
                        className={"min-w-0 flex-1 text-center whitespace-nowrap " + ("font-medium text-text-primary" if d["today"] else "")}
                    >{"Today" if d["today"] else d["label"]}</span>
                }
            }
        </div>
    </div>;
}
