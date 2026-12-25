impl StepAdd(label: str, onAdd: Callable[[], any]) -> JsxElement {
    return <button
        type="button"
        aria-label={"Add a task to " + label}
        onClick={onAdd}
        className="ml-auto flex size-7 shrink-0 items-center justify-center rounded-md text-text-tertiary opacity-0 transition-opacity outline-none group-hover/step:opacity-100 hover:bg-bg-hover hover:text-text-primary focus-visible:opacity-100 focus-visible:ring-2 focus-visible:ring-ring max-lg:opacity-100"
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
