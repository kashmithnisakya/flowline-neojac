impl SetByFlowline(note: str = "") -> JsxElement {
    return <span
        data-set-by="flowline"
        title={note}
        className="inline-flex h-7 shrink-0 items-center gap-1.5 text-meta text-text-secondary"
    ><svg
            width={14}
            height={14}
            viewBox="0 0 16 16"
            fill="none"
            stroke="currentColor"
            strokeWidth={1.5}
            strokeLinecap="round"
            strokeLinejoin="round"
            className="shrink-0 text-text-tertiary"
            aria-hidden="true"
        >
            <rect x={3.25} y={7.25} width={9.5} height={6.5} rx={1.5} />
            <path d="M5.5 7.25V5a2.5 2.5 0 0 1 5 0v2.25" />
        </svg>
        Set by Flowline
    </span>;
}
