impl sparkPoints(values: list[int]) -> list[list[float]] {
    count = len(values);
    low = values[0] if count > 0 else 0;
    high = low;
    for v in values {
        if v < low {
            low = v;
        }
        if v > high {
            high = v;
        }
    }
    floor = SPARK_H - SPARK_PAD;
    gap = (SPARK_W - 2 * SPARK_PAD) / (count - 1) if count > 1 else 0.0;
    flat = floor if high == 0 else SPARK_H / 2;
    points: list[list[float]] = [];
    for (i, v) in enumerate(values) {
        y = flat;
        if high > low {
            y = floor - (v - low) * (SPARK_H - 2 * SPARK_PAD) / (high - low);
        }
        points.append([int((SPARK_PAD + i * gap) * 10) / 10, int(y * 10) / 10]);
    }
    return points;
}

impl Spark(values: list[int], label: str) -> JsxElement {
    points = sparkPoints(values);
    newest = points[len(points) - 1] if len(points) > 0 else [0.0, 0.0];
    line = " ".join([
        ("M" if i == 0 else "L") + str(p[0]) + " " + str(p[1])
        for (i, p) in enumerate(points)
    ]);
    return <svg
        className="h-6 w-18 min-w-0 shrink text-text-tertiary"
        viewBox={"0 0 " + str(SPARK_W) + " " + str(SPARK_H)}
        preserveAspectRatio="xMaxYMax meet"
        role="img"
        aria-label={label}
        data-spark=""
    >
        <title>{label}</title>
        <path
            d={line}
            fill="none"
            stroke="currentColor"
            strokeWidth={1.5}
            strokeLinejoin="round"
            strokeLinecap="round"
        />
        <circle cx={newest[0]} cy={newest[1]} r={2.5} fill="currentColor" />
    </svg>;
}
