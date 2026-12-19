impl PersonForm(
    first: str,
    last: str,
    role: str,
    firstError: str,
    busy: bool,
    editing: bool,
    onField: Callable[[str, str], any],
    onSubmit: Callable[[any], any],
    onCancel: Callable[[], any],
) -> JsxElement {
    return <form
        onSubmit={onSubmit}
        noValidate={True}
        className="grid grid-cols-[minmax(0,1fr)_minmax(0,1fr)] gap-2 p-3"
    >
        <Label htmlFor="setup-first" className="sr-only">First name</Label>
        <Input
            id="setup-first"
            value={first}
            autoComplete="off"
            aria-invalid={firstError != ""}
            aria-describedby={"setup-first-error" if firstError else None}
            onChange={lambda (e: any) { onField("first", e.target.value) }}
            placeholder="First name"
            autoFocus={True}
            className="h-10"
        />
        <Label htmlFor="setup-last" className="sr-only">Last name</Label>
        <Input
            id="setup-last"
            value={last}
            autoComplete="off"
            onChange={lambda (e: any) { onField("last", e.target.value) }}
            placeholder="Last name"
            className="h-10"
        />
        {
            if firstError {
                <div key="first-error" className="col-span-2">
                    <FieldError id="setup-first-error" message={firstError} />
                </div>
            }
        }
        <div className="col-span-2 flex min-w-0 gap-2">
            <Label htmlFor="setup-role" className="sr-only">Role (optional)</Label>
            <Input
                id="setup-role"
                value={role}
                autoComplete="off"
                onChange={lambda (e: any) { onField("role", e.target.value) }}
                placeholder="Role (optional)"
                className="h-10 min-w-0 flex-1"
            />
            <Button
                type="submit"
                variant="outline"
                disabled={busy}
                className="h-10 flex-none px-4 font-semibold"
            >
                {
                    if busy {
                        <Spinner key="sp" />
                    }
                }
                {"Save" if editing else "Add"}
            </Button>
            {
                if editing {
                    <Button
                        key="cancel"
                        type="button"
                        variant="ghost"
                        disabled={busy}
                        className="h-10 flex-none px-3"
                        onClick={lambda { onCancel() }}
                    >Cancel</Button>
                }
            }
        </div>
    </form>;
}
