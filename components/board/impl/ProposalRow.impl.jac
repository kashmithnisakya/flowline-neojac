impl ProposalRow(
    title: str, role: str, due: str, moving: bool, onOpenAsk: Callable[[], any]
) -> JsxElement {
    return <button
        type="button"
        data-proposal="true"
        onClick={lambda { onOpenAsk() }}
        className={"my-1 flex w-full flex-col gap-1 rounded-md border border-dashed border-ai bg-ai-wash py-2 pr-2 pl-2 text-left lg:grid lg:h-10 lg:items-center lg:gap-x-3 lg:py-0 " + ROW_COLUMNS}
    >
        <span className="flex min-w-0 items-center gap-3 lg:col-span-2">
            <span className="flex w-4 shrink-0 justify-center"><AiMark /></span>
            <span className="min-w-0 truncate text-ui font-medium">{title}</span>
            <span data-proposal-note="true" className="shrink-0 text-meta text-ai">
                {"Proposed move" if moving else "Proposed by Ask"}
            </span>
        </span>
        <span data-col="0" className="hidden min-w-0 lg:flex">
            {
                if role {
                    <RoleChip key="role" role={role} />
                }
            }
        </span>
        <span data-col="1" className="num hidden text-meta text-text-secondary lg:inline">
            {prettyDay(due) if due else ""}
        </span>
        <span data-col="2" className="hidden lg:inline" />
        <span data-col="3" className="hidden text-meta text-ai lg:inline">
                Not applied yet
            </span>
    </button>;
}
