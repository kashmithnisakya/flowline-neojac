impl PreviewBoard(
    project: str, people: list[str], steps: list[dict[str, any]], waiting: bool = False
) -> JsxElement {
    faces = people[:SHOWN];
    more = len(people) - len(faces);
    tally = "No people yet";
    if len(people) == 1 {
        tally = "1 person";
    } elif len(people) > 1 {
        tally = str(len(people)) + " people";
    }
    return <div className="flex min-w-0 flex-1 flex-col p-3 @min-[29rem]:p-4">
        <span className="flex h-7 min-w-0 items-center gap-2">
            <ProjectDot i={0} />
            {
                if project {
                    <span
                        key="name"
                        data-preview="project"
                        className="truncate text-reading font-semibold"
                    >{project}</span>
                } else {
                    <span key="bar" className="h-2.5 w-32 rounded-sm bg-bg-selected" />
                }
            }
        </span>
        <span data-preview="people" className="flex h-10 min-w-0 items-center gap-1">
            {
                for (i, n) in enumerate(faces) {
                    <Avatar key={str(i)} name={n} size="xs" />
                }
            }
            {
                if more > 0 {
                    <span
                        key="more"
                        className="inline-flex h-6 min-w-6 flex-none items-center justify-center rounded-full bg-bg-selected px-1.5 text-meta font-medium text-text-secondary"
                    >{"+" + str(more)}</span>
                }
            }
            {
                if waiting {
                    <span key="bar" className="h-2 w-24 rounded-sm bg-bg-selected" />
                } else {
                    <span
                        key="tally"
                        className={"meta truncate " + ("ml-1.5" if len(people) > 0 else "")}
                    >{tally}</span>
                }
            }
        </span>
        {
            if len(steps) > 0 {
                <span key="steps" data-preview="steps" className="flex min-w-0 flex-col">
                    {
                        for s in steps {
                            <span
                                key={s["name"]}
                                className="flex h-[30px] min-w-0 items-center gap-2 border-t border-border-subtle"
                            >
                                <StepIcon color={s["color"]} kind={s["kind"]} />
                                <span className="truncate font-medium">{s["name"]}</span>
                            </span>
                        }
                    }
                </span>
            } else {
                <span key="waiting" className="flex min-w-0 flex-col">
                    {
                        for w in WAITING {
                            <span
                                key={w}
                                className="flex h-[30px] items-center border-t border-border-subtle"
                            ><span className={"h-2 rounded-sm bg-bg-selected " + w} /></span>
                        }
                    }
                </span>
            }
        }
    </div>;
}
