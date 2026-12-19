impl dayNumber(iso: str) -> int {
    return int(new(Date, iso + "T00:00:00Z").getTime() / DAY_MS + 0.5);
}

impl isoOfDay(n: int) -> str {
    return new(Date, n * DAY_MS).toISOString()[:10];
}

impl shiftIso(iso: str, days: int) -> str {
    return isoOfDay(dayNumber(iso) + days);
}

impl mondayOf(iso: str) -> str {
    return shiftIso(iso, -((dayNumber(iso) + 3) % 7));
}

impl weeksIn(first: str, last: str) -> int {
    return (dayNumber(last) - dayNumber(first) + 1) // 7;
}

impl ticksOf(origin: int, weeks: int) -> list[dict[str, int]] {
    stride = (weeks + 11) // 12;
    out: list[dict[str, int]] = [];
    at = 0;
    while at < weeks {
        out.append({"day": origin + 7 * at, "weeks": min(stride, weeks - at)});
        at = at + stride;
    }
    return out;
}

impl pct(days: int, total: int) -> str {
    return str(days * 100.0 / total) + "%";
}

impl spanStyle(first: str, last: str, origin: int, total: int) -> dict[str, str] {
    a = dayNumber(first) - origin;
    b = dayNumber(last) - origin + 1;
    a = 0 if a < 0 else a;
    b = total if b > total else b;
    width = b - a if b > a else 1;
    return {
        "left": "min(" + pct(a, total) + ", calc(100% - 28px))",
        "width": "max(28px, " + pct(width, total) + ")",
    };
}
