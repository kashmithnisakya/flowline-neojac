impl cellsOf(first: str, last: str, week: str) -> list[int] {
    a = dayNumber(first) - dayNumber(week);
    b = dayNumber(last) - dayNumber(week) + 1;
    a = 0 if a < 0 else (6 if a > 6 else a);
    b = 7 if b > 7 else (a + 1 if b <= a else b);
    return [a, b];
}

impl WeekBar(first: str, last: str, week: str, tone: str) -> JsxElement {
    cells = cellsOf(first, last, week);
    edges = ("rounded-l-full " if first >= week else "")
        + ("rounded-r-full " if dayNumber(last) - dayNumber(week) < 7 else "");
    return <span
        className="relative mt-1.5 grid h-1.5 grid-cols-7 gap-px"
        data-week-bar="true"
        aria-hidden="true"
    >
        {
            for day in range(7) {
                <span key={str(day)} className="bg-border-subtle" />
            }
        }
        <span
            className={"absolute inset-y-0 " + edges + TONES[tone]}
            style={{"left": str(cells[0] * 100.0 / 7) + "%", "width": str((cells[1] - cells[0]) * 100.0 / 7) + "%"}}
            data-roadmap-bar={tone}
        />
    </span>;
}
