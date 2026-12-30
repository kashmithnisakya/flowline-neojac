impl GettingStarted(path: str) -> JsxElement {
    has view: any = cachedView();

    useEffect(
        lambda -> any {
            w: any = window;
            onView = lambda (e: any) { view = cachedView(); };
            w.addEventListener("flowline:workspace", onView);
            return lambda { w.removeEventListener("flowline:workspace", onView); };
        },
        [],
    );

    items = guideItems(view);
    if not guideOpen(items, view) {
        return <></>;
    }
    left = [i for i in items if not i.done];
    done = len(items) - len(left);
    return <section
        data-guide="true"
        aria-labelledby="guide-title"
        className="surface flex flex-col gap-2 p-3"
    >
        <div className="flex items-baseline justify-between gap-2">
            <h2 id="guide-title" className="text-ui font-semibold">Getting started</h2>
            <span className="num text-meta text-text-tertiary">
                {str(done) + " of " + str(len(items))}
            </span>
        </div>
        <div aria-hidden="true" className="h-1 overflow-hidden rounded-full bg-muted">
            <div
                className="h-1 rounded-full bg-text-primary"
                style={{"width": str(done * 100 / len(items)) + "%"}}
            />
        </div>
        <ol className="flex flex-col">
            {[
                <GuideRow key={i.key} item={i} next={i.key == left[0].key} />
                for i in items
            ]}
        </ol>
        <Button
            size="sm"
            variant="outline"
            data-guide-next={left[0].key}
            className="w-full"
            onClick={lambda { openGuideItem(left[0].key, path, view); }}
        >{left[0].label}</Button>
        <button
            type="button"
            data-guide-hide="true"
            onClick={lambda { launch(noteGuide("hide")); }}
            className="h-6 text-meta text-text-tertiary hover:text-text-primary"
        >Hide this list</button>
    </section>;
}
