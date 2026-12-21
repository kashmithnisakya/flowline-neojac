impl SetByFlowline(note: str = "") -> JsxElement {
    return <span
        data-set-by="flowline"
        title={note}
        className="inline-flex h-7 shrink-0 items-center gap-1.5 text-meta text-text-secondary"
    ><LockIcon className="text-text-tertiary" />
        Set by Flowline
    </span>;
}
