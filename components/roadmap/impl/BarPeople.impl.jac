impl BarPeople(names: list[str]) -> JsxElement {
    most = min(len(names), 3);
    return <>
        {
            for room in range(most) {
                <span
                    key={str(room)}
                    className={"items-center gap-0.5 " + (FROM[room] if room + 1 == most else ONLY[room])}
                >
                    {
                        for (i, who) in enumerate(
                            names if len(names) <= room + 1 else names[:room]
                        ) {
                            <Avatar key={str(i)} name={who} size="xs" />
                        }
                    }
                    {
                        if len(names) > room + 1 {
                            <span
                                key="more"
                                className={"inline-flex size-6 shrink-0 items-center justify-center rounded-full num text-meta font-medium text-text-secondary " + ("" if room > 0 else "border border-text-tertiary")}
                            >{("+" if room > 0 else "") + str(len(names) - room)}</span>
                        }
                    }
                </span>
            }
        }
    </>;
}
