impl RoadmapAgenda(
    fromDate: str,
    weeks: int,
    today: str,
    groups: list[dict[str, any]],
    onOpen: Callable[[str], any],
    placeholder: int = 0,
) -> JsxElement {
    parts = partsOf(groups, fromDate, weeks, today) if placeholder == 0 else [];
    shape = ",".join([str(len(p["items"])) for p in parts]);
    useEffect(
        lambda {
            if placeholder == 0 and len(groups) > 0 {
                try {
                    localStorage.setItem(ROADMAP_SHAPE_KEY, "[" + shape + "]");
                } except Exception as e {
                    console.warn("The roadmap shape is not kept in this browser", e);
                }
            }
        },
        [shape, placeholder],
    );
    return <div
        className="surface overflow-hidden rounded-xl"
        data-roadmap-agenda="true"
    >
        <div className="-mb-px">
            {
                if placeholder > 0 {
                    <AgendaSkeleton key="ph" fallback={placeholder} />
                }
            }
            {
                for p in parts {
                    <AgendaWeek key={p["key"]} part={p} today={today} onOpen={onOpen} />
                }
            }
        </div>
    </div>;
}
