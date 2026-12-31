impl PickMenu(
    id: str,
    value: str,
    options: list[list[str]],
    onPick: Callable[[str], any],
    placeholder: str = "",
) -> JsxElement {
    offersBlank = len([o for o in options if o[0] == ""]) > 0;
    held = BLANK if value == "" and offersBlank else value;
    return <Select
        value={held}
        onValueChange={lambda (picked: str) { onPick("" if picked == BLANK else picked) }}
    >
        <SelectTrigger id={id} className="h-8 w-full min-w-0 max-lg:min-h-11">
            <SelectValue placeholder={placeholder} />
        </SelectTrigger>
        <SelectContent>
            {
                for o in options {
                    <SelectItem key={o[0] or BLANK} value={o[0] or BLANK}>
                        {o[1]}
                    </SelectItem>
                }
            }
        </SelectContent>
    </Select>;
}
