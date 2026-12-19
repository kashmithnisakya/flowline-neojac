impl MoreRoles(
    count: int, others: int, shown: bool, span: int, onShow: Callable[[bool], any]
) -> JsxElement {
    many = count != 1;
    lead = "No role owns a step yet"
        if others == 0
        else (
            str(count)
            + ("" if shown else " more")
            + (" roles own" if many else " role owns")
            + " no step yet"
        );
    press = ("Hide " if shown else "Show ") + ("them" if many else "it");
    return <tr data-more-roles={"shown" if shown else "hidden"}>
        <td colSpan={span} className="text-[12.5px] text-text-tertiary">
            <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
                <p className="min-w-0">
                    {lead + ", so a responsibility would never run."}
                    {
                        if others == 0 {
                            <span key="where">{" A step gets its owner on the "}<Link
                                    to="/flowlines"
                                    className="text-text-primary underline underline-offset-2"
                                >flow line</Link>.
                            </span>
                        }
                    }
                </p>
                <button
                    type="button"
                    tabIndex={0}
                    aria-expanded={shown}
                    aria-label={press + ": " + ("roles" if many else "the role") + " with no step"}
                    className="text-text-primary underline underline-offset-2"
                    onClick={lambda { onShow(not shown) }}
                >{press}</button>
            </div>
        </td>
    </tr>;
}
