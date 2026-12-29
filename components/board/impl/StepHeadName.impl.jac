impl StepHeadName(
    label: str, color: str, kind: str, count: int, note: str = ""
) -> JsxElement {
    return <>
        <StepIcon color={color} kind={kind} size={14} />
        <span className="flex min-w-0 items-baseline gap-2">
            <span className="section-title truncate">{label}</span>
            <span
                key={note or ("n" + str(count))}
                className={"count-in text-ui text-text-tertiary" + ("" if note else " num")}
            >{note or str(count)}</span>
        </span>
    </>;
}
