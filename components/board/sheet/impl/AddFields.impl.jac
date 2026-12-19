impl AddFields(labels: list[list[str]], onReveal: Callable[[str], any]) -> JsxElement {
    if len(labels) == 0 {
        return <span hidden={True} />;
    }
    return <div className="-ml-2 flex flex-wrap gap-1.5 max-lg:gap-y-4">
        {
            for f in labels {
                <button
                    key={f[0]}
                    type="button"
                    onClick={lambda { onReveal(f[0]) }}
                    className="inline-flex h-[26px] max-lg:h-7 items-center gap-1 rounded-md px-2 text-[12.5px] text-text-secondary transition-colors hover:bg-bg-hover hover:text-text-primary"
                >
                    {
                        if f[0] != "project" {
                            <span key="plus" aria-hidden="true">+</span>
                        }
                    }
                    {f[1]}
                </button>
            }
        }
    </div>;
}
