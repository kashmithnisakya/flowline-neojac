impl AgendaWeek(
    part: dict[str, any], today: str, onOpen: Callable[[str], any]
) -> JsxElement {
    rows: list[dict[str, any]] = part["items"];
    title: str = part["title"];
    dates: str = part["dates"];
    count = "nothing due";
    if len(rows) > 0 {
        count = "1 task" if len(rows) == 1 else str(len(rows)) + " tasks";
    }
    tint = "text-danger" if part["key"] == LATE_KEY else "";
    return <div
        role="group"
        aria-label={title + (", " + dates if dates else "") + ", " + count}
        data-agenda-week={part["key"]}
    >
        <div
            className="flex h-9 items-center gap-2 border-b border-border-subtle px-3 text-ui"
        >
            <span
                className={("font-semibold " + tint) if len(rows) > 0 else "font-medium text-text-secondary"}
            >{title}</span>
            {
                if dates {
                    <span key="dates" className="meta num">{dates}</span>
                }
            }
            <span className="meta num ml-auto">
                {str(len(rows)) if len(rows) > 0 else "Nothing due"}
            </span>
        </div>
        {
            for it in rows {
                <AgendaRow key={it["t"].id} it={it} today={today} onOpen={onOpen} />
            }
        }
    </div>;
}
