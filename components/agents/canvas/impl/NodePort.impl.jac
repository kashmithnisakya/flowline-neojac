impl NodePort(side: str, label: str, linking: bool, onClick: Callable[[], any]) -> JsxElement {
    return <button
        type="button"
        aria-label={label}
        className={"absolute top-1/2 size-3.5 -translate-y-1/2 rounded-full border-2 bg-card max-lg:after:-inset-y-4.5 " + ("-left-2 max-lg:after:-left-3 max-lg:after:-right-5.5 " if side == "in" else "-right-2 max-lg:after:-left-5.5 max-lg:after:-right-3 ") + ("border-ring bg-ring" if linking else "border-muted-foreground hover:border-ring")}
        onClick={lambda (e: any) {
            e.stopPropagation();
            launch(onClick());
        }}
    />;
}
