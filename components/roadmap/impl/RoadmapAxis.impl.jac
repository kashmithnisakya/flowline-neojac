impl RoadmapAxis(fromDate: str, weeks: int, today: str) -> JsxElement {
    origin = dayNumber(fromDate);
    now = dayNumber(today);
    ticks = ticksOf(origin, weeks);
    full = ticks[0]["weeks"] if len(ticks) > 0 else 1;
    return <div className="flex border-b" aria-hidden="true">
        <LabelCell className="flex h-7 items-center text-meta text-text-tertiary">
                Task
            </LabelCell>
        <div className="flex flex-1">
            {
                for tick in ticks {
                    <div
                        key={isoOfDay(tick["day"])}
                        className="relative flex shrink-0 items-center overflow-hidden border-l border-border-subtle px-1.5 num text-meta whitespace-nowrap text-text-tertiary"
                        style={{"width": pct(tick["weeks"], weeks)}}
                    >
                        {
                            if now >= tick["day"] and now < tick["day"] + 7 * tick["weeks"] {
                                <span
                                    className="absolute font-medium text-primary"
                                    style={{"left": todayLeft(now - tick["day"], 7 * tick["weeks"])}}
                                    data-roadmap-today="true"
                                >Today</span>
                            } elif tick["weeks"] == full {
                                prettyDay(isoOfDay(tick["day"]));
                            }
                        }
                    </div>
                }
            }
        </div>
    </div>;
}

impl todayLeft(days: int, total: int) -> str {
    return "clamp(6px, calc(" + str((days + 0.5) * 100.0 / total) + "% - 17px), calc(100% - 38px))";
}

impl WeekLines(origin: int, weeks: int) -> JsxElement {
    return <div
        className={"pointer-events-none absolute inset-y-0 right-0 flex " + LABEL_OFFSET}
        aria-hidden="true"
    >
        {
            for tick in ticksOf(origin, weeks) {
                <div
                    key={isoOfDay(tick["day"])}
                    className="shrink-0 border-l border-border-subtle"
                    style={{"width": pct(tick["weeks"], weeks)}}
                />
            }
        }
    </div>;
}
