impl SkillFoot(editing: bool, size: int, places: list[str]) -> JsxElement {
    over = size > AGENT_SETUP["prompt"];
    rule = "read only, change nothing";
    if len(places) > 0 {
        rule = "change files only on "
            + placesText(places)
            + ", and read only elsewhere";
    }
    return <footer
        className="flex flex-wrap items-start gap-x-4 gap-y-1 border-t px-4 py-3 text-meta text-text-secondary @min-[44rem]:px-6"
    >
        <p className="flex min-w-0 flex-1 basis-64 gap-2">
            <LockIcon className="mt-0.5 text-text-tertiary" />
            {"Flowline always adds the task, its step and one rule: "
                + rule
                + ". The skill file can't change that."}
        </p>
        {
            if editing {
                <span
                    key="count"
                    data-skill-count="true"
                    className={"num shrink-0" + (" text-destructive" if over else "")}
                >
                    {countText(size)
                        + " of "
                        + countText(AGENT_SETUP["prompt"])
                        + " characters"}
                </span>
            }
        }
    </footer>;
}
