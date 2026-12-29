impl StationMark(
    kind: str, color: str = "slate", selected: bool = False
) -> JsxElement {
    knock = {"stroke": "var(--kind-knockout, var(--card))"};
    ring = "stroke-foreground"
        if selected
        else "stroke-transparent group-hover:stroke-border-strong";
    return <svg
        width={48}
        height={48}
        viewBox="0 0 48 48"
        aria-hidden="true"
        className={"shrink-0 " + stepIcon(color)}
    >
        <circle
            cx={24}
            cy={24}
            r={22}
            fill="none"
            strokeWidth={1.5}
            className={"transition-colors " + ring}
        />
        {
            if kind == "handoff" {
                <rect
                    key="diamond"
                    x={12}
                    y={12}
                    width={24}
                    height={24}
                    rx={3}
                    transform="rotate(45 24 24)"
                    className="fill-card"
                    stroke="currentColor"
                    strokeWidth={2}
                />
            } elif kind == "blocked" {
                <g key="stop">
                    <path
                        d="M18.6 11h10.8L37 18.6v10.8L29.4 37H18.6L11 29.4V18.6z"
                        fill="currentColor"
                    />
                    <path
                        d="M18 24h12"
                        style={knock}
                        strokeWidth={2.4}
                        strokeLinecap="round"
                    />
                </g>
            } elif kind == "done" {
                <g key="done">
                    <circle cx={24} cy={24} r={13} fill="currentColor" />
                    <path
                        d="m18.5 24.3 3.8 3.8 7.4-7.8"
                        fill="none"
                        style={knock}
                        strokeWidth={2.2}
                        strokeLinecap="round"
                        strokeLinejoin="round"
                    />
                </g>
            } else {
                <g key="ring">
                    <circle
                        cx={24}
                        cy={24}
                        r={13}
                        className="fill-card"
                        stroke="currentColor"
                        strokeWidth={2}
                    />
                    {
                        if kind != "start" {
                            <path
                                key="half"
                                d="M24 11a13 13 0 0 1 0 26z"
                                fill="currentColor"
                            />
                        }
                    }
                </g>
            }
        }
    </svg>;
}
