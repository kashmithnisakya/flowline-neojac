impl smallWindow -> bool {
    w: any = window;
    return bool(w.matchMedia("(max-width: 767.98px)").matches);
}

impl ChooseAgent(
    open: bool, opener: str, onOpenChange: Callable[[bool], any], children: any = None
) -> JsxElement {
    has narrow: bool = smallWindow();

    back = lambda (e: any) {
        e.preventDefault();
        found: any = document.getElementById(opener);
        if bool(found) {
            found.focus();
        }
    };
    if narrow {
        return <Sheet open={open} onOpenChange={onOpenChange}>
            <SheetContent
                side="bottom"
                data-choose="sheet"
                className="flex max-h-[92dvh] flex-col gap-0 overflow-y-auto rounded-t-xl p-0"
                onCloseAutoFocus={back}
            >
                <SheetHeader className="shrink-0 gap-1 px-4 pt-4 pb-4">
                    <SheetTitle className="pr-12 text-section font-semibold">
                        {CHOOSE_TITLE}
                    </SheetTitle>
                    <SheetDescription className="text-ui text-pretty text-text-secondary">
                        {CHOOSE_HELP}
                    </SheetDescription>
                </SheetHeader>
                {children}
            </SheetContent>
        </Sheet>;
    }
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent
            data-choose="dialog"
            className="gap-0 p-0 sm:max-w-[560px]"
            onCloseAutoFocus={back}
        >
            <DialogHeader className="gap-1 px-6 pt-6 pb-4">
                <DialogTitle className="pr-8 text-section font-semibold">
                    {CHOOSE_TITLE}
                </DialogTitle>
                <DialogDescription className="text-ui text-pretty text-text-secondary">
                    {CHOOSE_HELP}
                </DialogDescription>
            </DialogHeader>
            {children}
        </DialogContent>
    </Dialog>;
}
