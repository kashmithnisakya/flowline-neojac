impl TodayMark(left: str) -> JsxElement {
    return <span
        className="pointer-events-none absolute inset-y-0 w-px -translate-x-1/2 bg-text-primary"
        style={{"left": left}}
        aria-hidden="true"
    />;
}
