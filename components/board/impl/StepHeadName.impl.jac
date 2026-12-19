impl StepHeadName(label: str, color: str, kind: str, count: int, note: str = "") -> JsxElement {
    return <>
        <StepIcon color={color} kind={kind} size={14} />
        <span className="truncate text-ui font-semibold">{label}</span>
        <span className={"text-ui text-text-tertiary" + ("" if note else " num")}>
            {note or str(count)}
        </span>
    </>;
}
