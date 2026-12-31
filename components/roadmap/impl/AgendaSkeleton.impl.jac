impl cachedParts(fallback: int) -> list[int] {
    try {
        raw = localStorage.getItem(ROADMAP_SHAPE_KEY) or "";
        parsed: any = JSON.parse(raw) if raw else [];
        out: list[int] = [];
        total = 0;
        for n in parsed {
            m = int(n) if n else 0;
            m = 0 if m < 0 else m;
            if len(out) < 8 and total < 12 {
                out.append(min(m, 12 - total));
                total = total + m;
            }
        }
        return out if total > 0 else [fallback];
    } except Exception {
        return [fallback];
    }
}

impl AgendaSkeleton(fallback: int) -> JsxElement {
    return <div aria-hidden="true">
        {
            for (pi, n) in enumerate(cachedParts(fallback)) {
                <div key={"pp" + str(pi)}>
                    <div
                        className="flex h-9 items-center border-b border-border-subtle px-3"
                    ><Skeleton className="h-3.5 w-24" /></div>
                    {
                        for i in range(n) {
                            <div
                                key={"pr" + str(i)}
                                className="flex h-16 items-start gap-2 border-b border-border-subtle px-3 py-2"
                            >
                                <Skeleton
                                    className="mt-0.5 size-3.5 shrink-0 rounded-full"
                                />
                                <span className="flex min-w-0 flex-1 flex-col">
                                    <Skeleton
                                        className={"mt-0.5 h-3.5 " + PH_TITLES[(pi + i) % 4]}
                                    />
                                    <Skeleton className="mt-2 h-3 w-2/5" />
                                    <Skeleton
                                        className={"mt-2.5 h-1.5 " + PH_BARS[(pi * 3 + i) % 4]}
                                    />
                                </span>
                                <Skeleton
                                    className="mt-1.5 size-6 shrink-0 rounded-full"
                                />
                            </div>
                        }
                    }
                </div>
            }
        }
    </div>;
}
