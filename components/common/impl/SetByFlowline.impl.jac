impl SetByFlowline(note: str = "") -> JsxElement {
    return <span
        data-set-by="flowline"
        title={note}
        className="inline-flex h-7 shrink-0 items-center rounded-md border px-2 text-meta text-text-secondary"
    >
        Set by Flowline
    </span>;
}
