impl WorkspaceRail(
    items: list[list[str]], current: str, onSelect: Callable[[str], any]
) -> JsxElement {
    has stripRef: Ref[any] = Ref();
    useEffect(
        lambda -> any { return watchStrip(stripRef.current, "[aria-current=location]"); }, []
    );
    useEffect(
        lambda {
            strip: any = stripRef.current;
            tab: any = strip.querySelector("[aria-current=location]") if strip else None;
            showItem(strip, tab, False);
        },
        [current],
    );

    return <nav
        aria-label="Workspace sections"
        className="sticky top-(--phone-bar) z-30 -mx-4 border-b bg-background py-2 sm:-mx-6 md:top-[calc(var(--phone-bar)+1.25rem)] md:z-auto md:mx-0 md:border-b-0 md:bg-transparent md:py-0 lg:top-3.5"
    >
        <h1 className="page-title hidden px-2 pb-3 md:block">Workspace</h1>
        <div
            ref={stripRef}
            className="scroll-strip flex gap-1 overflow-x-auto px-4 sm:px-6 md:flex-col md:gap-px md:overflow-visible md:px-0"
        >
            {
                for item in items {
                    <a
                        key={item[0]}
                        href={"/workspace?tab=" + item[0]}
                        aria-current={"location" if current == item[0] else None}
                        className={"flex h-[30px] max-lg:h-11 shrink-0 items-center rounded-md px-2 text-[13px] whitespace-nowrap transition-colors " + ("bg-bg-selected font-medium text-text-primary" if current == item[0] else "text-text-secondary hover:bg-bg-hover hover:text-text-primary")}
                        onClick={lambda (e: MouseEvent) {
                            if not (e.metaKey or e.ctrlKey or e.shiftKey) {
                                e.preventDefault();
                                launch(onSelect(item[0]));
                            }
                        }}
                    >{item[1]}</a>
                }
            }
        </div>
    </nav>;
}
