impl ChecklistRow(
    item: dict[str, any],
    busy: bool,
    onSet: Callable[[str, str, str], any],
    onRemove: Callable[[str], any],
) -> JsxElement {
    has renaming: bool = False,
        newText: str = "";
    async def rename {
        if not renaming {
            return;
        }
        text = newText.strip();
        renaming = False;
        if text and text != item["text"] {
            await onSet(item["id"], "", text);
        }
    }
    return <li
        className="group flex min-h-8 max-lg:min-h-11 items-center gap-3 max-lg:gap-4 border-b"
    >
        <Checkbox
            checked={bool(item["done"])}
            disabled={busy}
            aria-label={"Done: " + str(item["text"])}
            onCheckedChange={lambda (on: bool) { launch(onSet(item["id"], "yes" if on else "no", "")) }}
        />
        {
            if renaming {
                <input
                    key="edit"
                    data-checklist-rename="true"
                    aria-label={"Rename " + str(item["text"])}
                    className="h-8 max-lg:min-h-11 min-w-0 flex-1 bg-transparent text-ui outline-none"
                    value={newText}
                    autoFocus={True}
                    onChange={lambda (e: any) { newText = e.target.value; }}
                    onBlur={lambda { launch(rename()) }}
                    onKeyDown={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" {
                            e.preventDefault();
                            launch(rename());
                        } elif e.key == "Escape" {
                            renaming = False;
                        }
                    }}
                />
            } else {
                <button
                    key="text"
                    type="button"
                    title="Rename"
                    className={"min-w-0 flex-1 truncate py-1 max-lg:h-11 text-left text-ui " + ("text-text-tertiary line-through" if item["done"] else "")}
                    onClick={lambda {
                        renaming = True;
                        newText = item["text"];
                    }}
                >{item["text"]}</button>
            }
        }
        <button
            type="button"
            aria-label={"Remove " + str(item["text"])}
            disabled={busy}
            className="flex size-6 max-lg:size-11 flex-none items-center justify-center rounded-sm text-muted-foreground opacity-0 transition-opacity duration-150 hover:bg-accent hover:text-foreground focus-visible:opacity-100 group-hover:opacity-100 pointer-coarse:opacity-100"
            onClick={lambda { launch(onRemove(item["id"])) }}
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
