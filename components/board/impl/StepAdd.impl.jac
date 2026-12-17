impl StepAdd(label: str, onAdd: Callable[[], any], shown: bool = False) -> JsxElement {
    return <button
        type="button"
        aria-label={"Add a task to " + label}
        onClick={onAdd}
        className={"ml-auto flex size-7 shrink-0 items-center justify-center rounded-md text-text-tertiary transition-opacity outline-none hover:bg-bg-hover hover:text-text-primary focus-visible:ring-2 focus-visible:ring-ring" + ("" if shown else " opacity-0 group-hover/step:opacity-100 focus-visible:opacity-100 max-lg:opacity-100")}
    >
        <svg width={14} height={14} viewBox="0 0 16 16" aria-hidden="true">
            <path
                d="M8 3v10M3 8h10"
                stroke="currentColor"
                strokeWidth={1.5}
                strokeLinecap="round"
            />
        </svg>
    </button>;
}
