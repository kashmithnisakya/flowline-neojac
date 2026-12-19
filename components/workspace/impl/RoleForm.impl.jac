impl RoleForm(
    name: str,
    blurb: str,
    submitLabel: str,
    saving: bool,
    onName: Callable[[str], any],
    onBlurb: Callable[[str], any],
    onSubmit: Callable[[], any],
    onCancel: Callable[[], any],
    problem: str = "",
) -> JsxElement {
    has formRef: Ref[any] = Ref();
    useEffect(
        lambda {
            el: any = formRef.current;
            if el {
                el.scrollIntoView({"block": "nearest"});
            }
        },
        [],
    );

    return <form
        ref={formRef}
        className="flex scroll-mt-28 scroll-mb-24 flex-wrap items-center gap-2 lg:scroll-mb-6"
        onSubmit={lambda (e: any) {
            e.preventDefault();
            launch(onSubmit());
        }}
    >
        <Input
            className="h-8 w-48"
            placeholder="Role name"
            autoFocus={True}
            aria-invalid={bool(problem)}
            value={name}
            onChange={lambda (e: any) { onName(e.target.value) }}
        />
        {
            if problem {
                <p
                    key="problem"
                    role="alert"
                    className="basis-full text-meta text-destructive sm:order-last"
                >{problem}</p>
            }
        }
        <Input
            className="h-8 w-64 max-w-full"
            placeholder="What this role does (optional)"
            value={blurb}
            onChange={lambda (e: any) { onBlurb(e.target.value) }}
        />
        <Button type="submit" size="sm" disabled={saving or not name.strip()}>{submitLabel}</Button>
        <Button type="button" size="sm" variant="ghost" onClick={lambda { onCancel() }}>
                Cancel
            </Button>
    </form>;
}
