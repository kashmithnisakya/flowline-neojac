impl AddRow(
    label: str, onAdd: Callable[[], any], pad: str = "px-3", focus: bool = False
) -> JsxElement {
    has rowRef: Ref[any] = Ref();
    useEffect(
        lambda {
            el: any = rowRef.current;
            if focus and el {
                el.focus();
            }
        },
        [],
    );

    return <div className="border-t">
        <button
            ref={rowRef}
            type="button"
            className={"flex min-h-11 w-full items-center gap-2 text-[13px] font-medium text-text-secondary -outline-offset-2 transition-colors hover:bg-bg-hover hover:text-text-primary " + pad}
            onClick={lambda { onAdd() }}
        ><IconPlus />{label}</button>
    </div>;
}
