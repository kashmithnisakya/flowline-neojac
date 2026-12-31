impl cachedGroups(fallback: int) -> list[int] {
    try {
        raw = localStorage.getItem(ROADMAP_SHAPE_KEY) or "";
        parsed: any = JSON.parse(raw) if raw else [];
        out: list[int] = [];
        total = 0;
        for n in parsed {
            m = int(n) if n else 0;
            m = 1 if m < 1 else (12 if m > 12 else m);
            if len(out) < 6 and total + m <= 30 {
                out.append(m);
                total = total + m;
            }
        }
        return out if len(out) > 0 else [fallback];
    } except Exception {
        return [fallback];
    }
}

impl RoadmapSkeleton(fallback: int) -> JsxElement {
    return <div aria-hidden="true">
        {
            for (gi, n) in enumerate(cachedGroups(fallback)) {
                <div key={"pg" + str(gi)}>
                    <div
                        className="relative flex h-9 items-center gap-2 border-b border-border bg-card px-3"
                    >
                        <Skeleton className="size-3.5 shrink-0 rounded-full" />
                        <Skeleton className="h-4 w-28" />
                    </div>
                    {
                        for i in range(n) {
                            <div
                                key={"ph" + str(i)}
                                className="flex h-10 max-lg:h-[45px] w-full items-center border-b border-border-subtle"
                            >
                                <LabelCell className="flex h-full items-center">
                                    <Skeleton
                                        className={"h-3.5 " + PH_WIDTHS[(gi + i) % 4]}
                                    />
                                </LabelCell>
                                <span className="relative h-full flex-1">
                                    <Skeleton
                                        className="absolute top-1.5 max-lg:top-2 h-7 rounded-md"
                                        style={{"left": PH_LEFT[(gi * 3 + i) % 8], "width": PH_BAR[(gi * 3 + i) % 8]}}
                                    />
                                </span>
                            </div>
                        }
                    }
                </div>
            }
        }
    </div>;
}
