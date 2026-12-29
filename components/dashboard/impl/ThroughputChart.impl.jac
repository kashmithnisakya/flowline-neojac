impl ThroughputChart(
    days: list[dict[str, any]], pending: bool = False, note: str = ""
) -> JsxElement {
    moved = 0;
    for d in days {
        if not d["future"] {
            moved = moved + d["value"];
        }
    }
    return <Panel
        id="throughput"
        title="Throughput"
        busy={pending}
        fill={True}
        className="flex-1"
    >
        {
            if note {
                <p key="note" className="text-ui text-text-secondary">{note}</p>
            } else {
                <div key="body" className="flex flex-1 flex-col">
                    <p className="meta">Moves to Done this week, by day</p>
                    {
                        if pending {
                            <Skeleton
                                key="sk"
                                className="mt-4 h-[104px] w-full rounded-md"
                            />
                        } else {
                            <DayChart key="chart" days={days} />
                        }
                    }
                    {
                        if not pending and moved == 0 {
                            <p key="none" className="meta mt-2">
                                Nothing has moved to Done yet this week.
                            </p>
                        }
                    }
                </div>
            }
        }
    </Panel>;
}
