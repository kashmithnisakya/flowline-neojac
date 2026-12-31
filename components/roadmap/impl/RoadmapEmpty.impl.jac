impl RoadmapEmpty(
    text: str, action: str, onFit: Callable[[], any], busy: bool = False
) -> JsxElement {
    return <div
        className="flex flex-col items-center gap-4 px-6 py-12 text-center"
        aria-busy={busy}
    >
        <p className="max-w-md text-ui text-text-secondary">{text}</p>
        {
            if action == "fit" {
                <Button
                    key="fit"
                    variant="outline"
                    size="sm"
                    className="h-8 rounded-md px-4"
                    onClick={lambda { onFit() }}
                >
                    Fit to the work
                </Button>
            } elif action in LINKS {
                <Button
                    key="link"
                    size="sm"
                    className="h-8 rounded-md px-4"
                    asChild={True}
                ><Link to={LINKS[action][0]}>{LINKS[action][1]}</Link></Button>
            }
        }
    </div>;
}
