impl PlanMark(status: str) -> JsxElement {
    return <svg
        width={14}
        height={14}
        viewBox="0 0 16 16"
        fill="none"
        stroke="currentColor"
        strokeWidth={1.5}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
        className={"mt-0.5 shrink-0 " + ("text-text-primary" if status == "in_progress" else "text-text-tertiary")}
    >
        <circle cx={8} cy={8} r={6} />
        {
            if status == "completed" {
                <path key="done" d="m5.5 8.2 1.8 1.8 3.2-3.7" />
            } elif status == "in_progress" {
                <circle
                    key="now"
                    cx={8}
                    cy={8}
                    r={2.5}
                    fill="currentColor"
                    stroke="none"
                />
            }
        }
    </svg>;
}

impl planWord(status: str) -> str {
    if status == "completed" {
        return "Done: ";
    }
    return "Under way: " if status == "in_progress" else "Not done: ";
}

impl RunPlan(entries: list[PlanEntry], live: bool) -> JsxElement {
    finished = len([e for e in entries if e.status == "completed"]);
    shown = [
        e.status if live or e.status == "completed" else "pending"
        for e in entries
    ];
    return <section className="grid gap-2" aria-label="Plan" hidden={len(entries) == 0}>
        <div className="flex items-baseline justify-between gap-2">
            <h4 className="font-semibold">Plan</h4>
            <span className="num text-meta text-text-tertiary">
                {str(finished) + " of " + str(len(entries)) + " done"}
            </span>
        </div>
        <ol className="grid gap-1">
            {
                for (i, e) in enumerate(entries) {
                    <li
                        key={str(i)}
                        data-plan={shown[i]}
                        className="grid grid-cols-[14px_minmax(0,1fr)] gap-2 leading-[18px]"
                    >
                        <PlanMark status={shown[i]} />
                        <span
                            className={"break-words " + ("font-medium" if shown[i] == "in_progress" else "text-text-secondary")}
                        >
                            <span className="sr-only">{planWord(shown[i])}</span>
                            {e.text}
                        </span>
                    </li>
                }
            }
        </ol>
    </section>;
}
