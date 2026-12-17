impl PersonRow(
    member: MemberView,
    editing: bool,
    busy: bool,
    onEdit: Callable[[MemberView], any],
    onRemove: Callable[[str], any],
) -> JsxElement {
    return <li
        className={"flex min-h-11 min-w-0 items-center gap-2.5 px-3 py-2 text-[13.5px] " + ("bg-accent" if editing else "")}
    >
        <Avatar name={member.name} size="xs" />
        <button
            type="button"
            title="Edit"
            aria-label={"Edit " + member.name}
            aria-pressed={editing}
            disabled={busy}
            className="min-w-0 rounded-sm text-left font-medium hover:underline"
            onClick={lambda { onEdit(member) }}
        ><span className="block truncate">{member.name}</span></button>
        {
            if len(member.roles) > 0 {
                <span key="roles" className="meta truncate">{", ".join(member.roles)}</span>
            }
        }
        <button
            type="button"
            aria-label={"Remove " + member.name}
            disabled={busy}
            className="ml-auto flex size-7 flex-none items-center justify-center rounded-sm text-muted-foreground hover:bg-accent hover:text-foreground"
            onClick={lambda { launch(onRemove(member.id)) }}
        >
            <svg
                width={14}
                height={14}
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth={2}
                strokeLinecap="round"
                aria-hidden="true"
            ><path d="M18 6 6 18" /><path d="m6 6 12 12" /></svg>
        </button>
    </li>;
}
