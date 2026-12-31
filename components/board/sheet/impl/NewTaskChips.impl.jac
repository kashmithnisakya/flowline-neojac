impl NewTaskChips(
    form: dict[str, str],
    projects: list[Project],
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    moreOpen: bool,
    onField: Callable[[str, str], any],
    onMore: Callable[[], any],
) -> JsxElement {
    return <div
        className="flex flex-wrap items-center gap-2 max-lg:gap-y-4 sm:flex-nowrap sm:items-baseline"
    >
        <div
            className="flex min-w-0 flex-1 flex-wrap items-center gap-2 max-sm:contents max-lg:gap-y-4"
        >
            <Select
                value={form["project"]}
                onValueChange={lambda (v: str) { onField("project", v) }}
            >
                <SelectTrigger className={CHIP + " max-w-48"} aria-label="Project">
                    <SelectValue placeholder="Project" />
                </SelectTrigger>
                <SelectContent>
                    {
                        for p in projects {
                            <SelectItem key={jid(p)} value={jid(p)}>
                                <span className="truncate">{p.name}</span>
                            </SelectItem>
                        }
                    }
                </SelectContent>
            </Select>
            <Select
                value={form["status"]}
                onValueChange={lambda (v: str) { onField("status", v) }}
            >
                <SelectTrigger className={CHIP + " min-w-32"} aria-label="Step">
                    <SelectValue placeholder="Step" />
                </SelectTrigger>
                <SelectContent>
                    {
                        for (i, k) in enumerate(columnKeys) {
                            <SelectItem key={k} value={k}>
                                <StepName name={columnLabels[i]} color={colors[i]} />
                            </SelectItem>
                        }
                    }
                </SelectContent>
            </Select>
            <DatePicker
                value={form["due_date"]}
                placeholder="Due date"
                clearable={True}
                className={ADD + " w-auto! min-w-34 bg-transparent! font-normal!"}
                onChange={lambda (d: str) { onField("due_date", d) }}
            />
            <Select
                value={form["priority"]}
                onValueChange={lambda (v: str) { onField("priority", v) }}
            >
                <SelectTrigger className={CHIP + " min-w-24"} aria-label="Priority">
                    <SelectValue placeholder="Priority" />
                </SelectTrigger>
                <SelectContent>
                    <SelectItem value="High">High</SelectItem>
                    <SelectItem value="Medium">Medium</SelectItem>
                    <SelectItem value="Low">Low</SelectItem>
                </SelectContent>
            </Select>
        </div>
        <button
            type="button"
            aria-expanded={moreOpen}
            className={MORE + " min-w-12 shrink-0 justify-center"}
            onClick={lambda { onMore() }}
        >{"Less" if moreOpen else "More"}</button>
    </div>;
}
