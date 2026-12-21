impl CameOnNote(names: list[str], onSeen: Callable[[], any]) -> JsxElement {
    many = len(names) > 1;
    last = names[len(names) - 1];
    said = (", ".join(names[:len(names) - 1]) + " and " + last) if many else last;
    return <section
        data-came-on="true"
        aria-label="Agents are always on now"
        className="surface flex shrink-0 flex-wrap items-center gap-x-6 gap-y-3 px-4 py-3"
    >
        <p className="min-w-0 flex-1 basis-60 text-ui text-pretty">
            <span className="font-medium">Agents are always on now.</span>
            {" The "
                + said
                + (" agents were off. They run" if many else " agent was off. It runs")
                + " from now on, when a task lands on "
                + ("their steps." if many else "its step.")}
        </p>
        <Button variant="outline" onClick={lambda { onSeen() }}>Got it</Button>
    </section>;
}
