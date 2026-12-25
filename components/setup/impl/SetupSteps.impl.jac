impl SetupSteps(steps: list[dict[str, any]]) -> JsxElement {
    return <div className="grid gap-2">
        <p className="text-ui font-medium">Your flow line</p>
        <ol
            data-setup-steps="true"
            aria-label="Your flow line"
            className="flex flex-wrap gap-x-4 gap-y-2 rounded-md bg-muted p-3"
        >
            {
                for s in steps {
                    <li
                        key={str(s["name"])}
                        data-setup-step={str(s["name"])}
                        className="inline-flex items-center gap-1 text-ui"
                    >
                        <StepIcon color={str(s["color"])} kind={str(s["kind"])} size={14} />
                        {str(s["name"])}
                    </li>
                }
            }
        </ol>
        <p className="meta">{str(len(steps)) + " steps from a new GitHub issue to Done."}</p>
    </div>;
}
