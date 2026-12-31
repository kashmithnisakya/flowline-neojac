impl ToolGlyph(tool: str) -> JsxElement {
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
        className="shrink-0 text-text-tertiary"
    >
        {
            if tool == "read" {
                <path key="read" d="M4 2.5h5l3 3v8H4zM9 2.5v3h3M6 8.5h4M6 11h2.5" />
            } elif tool in ["edit", "delete", "move"] {
                <path key="edit" d="m10.5 3 2.5 2.5-7 7-3 .5.5-3zM9 4.5 11.5 7" />
            } elif tool == "search" {
                <g key="search">
                    <circle cx={7} cy={7} r={4.5} />
                    <path d="m10.5 10.5 3 3" />
                </g>
            } elif tool == "execute" {
                <path key="execute" d="m3 4.5 3.5 3.5L3 11.5M8.5 12H13" />
            } elif tool == "push" {
                <path key="push" d="M8 11V2.5M4.5 6 8 2.5 11.5 6M3.5 13.5h9" />
            } elif tool == "fetch" {
                <g key="fetch">
                    <circle cx={8} cy={8} r={5.75} />
                    <path
                        d="M2.5 8h11M8 2.5c3.5 3.5 3.5 7.5 0 11M8 2.5c-3.5 3.5-3.5 7.5 0 11"
                    />
                </g>
            } else {
                <circle
                    key="other"
                    cx={8}
                    cy={8}
                    r={2}
                    fill="currentColor"
                    stroke="none"
                />
            }
        }
    </svg>;
}
