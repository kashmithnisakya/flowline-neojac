impl Tick(done: bool) -> JsxElement {
    return <span
        aria-hidden="true"
        className={"grid size-3.5 shrink-0 place-items-center rounded-full " + ("bg-text-tertiary text-bg-elevated" if done else "border border-border-strong")}
    >
        {
            if done {
                <svg key="tick" viewBox="0 0 12 12" className="size-2.5">
                    <polyline
                        points="2.5 6.5 5 9 9.5 3.5"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="1.8"
                    />
                </svg>
            }
        }
    </span>;
}
