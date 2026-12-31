impl RoadmapGroup(
    group: dict[str, any], win: dict[str, any], onOpen: Callable[[str], any]
) -> JsxElement {
    color: str = group["color"];
    kind: str = group["kind"];
    items: list[dict[str, any]] = group["items"];
    blocked = kind == "blocked";
    return <div
        role="group"
        aria-label={group["name"]}
        data-step={group["key"]}
        className="scroll-mt-[calc(var(--phone-bar)+var(--line-h))] lg:scroll-mt-(--line-h)"
    >
        <div className="relative flex h-9 items-center border-b border-border bg-card">
            <span className="sticky left-0 z-20 flex min-w-0 items-center gap-2 px-3">
                <StepIcon color={color} kind={kind} size={14} />
                <span className="flex min-w-0 items-baseline gap-2">
                    <span className="section-title truncate">{group["name"]}</span>
                    <span className="num text-ui text-text-tertiary">
                        {str(len(items))}
                    </span>
                </span>
            </span>
        </div>
        {
            for it in items {
                <RoadmapRow
                    key={it["t"].id}
                    t={it["t"]}
                    first={it["first"]}
                    last={it["last"]}
                    blocked={blocked or it["t"].status == "Blocked"}
                    win={win}
                    onOpen={onOpen}
                />
            }
        }
    </div>;
}
