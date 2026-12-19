impl AiSwitch(
    enabled: bool, loading: bool, describedBy: str, onChanged: Callable[[], any]
) -> JsxElement {
    has saving: bool = False,
        asking: bool = False,
        target: bool = False,
        openerRef: Ref[any] = Ref();

    async def flip(wanted: bool) {
        if saving {
            return;
        }
        saving = True;
        target = wanted;
        try {
            result = await (root spawn SetAiEnabled(enabled=wanted));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                asking = False;
                await onChanged();
                toast.success(
                    "AI responsibilities turned on"
                        if wanted
                        else "AI responsibilities paused. Every setting is kept.",
                );
            } else {
                toast.error("Could not change the AI setting");
            }
        } except Exception as e {
            toast.error("Could not change the AI setting");
        }
        saving = False;
    }

    def giveBack(e: Event) {
        if openerRef.current {
            e.preventDefault();
            openerRef.current.focus();
        }
    }

    if loading {
        return <Skeleton className="h-[18.4px] w-8 shrink-0 rounded-full" />;
    }
    return <div className="flex shrink-0 items-center">
        <Switch
            aria-label="AI responsibilities"
            aria-describedby={describedBy}
            tabIndex={0}
            checked={target if saving else enabled}
            aria-busy={saving}
            onCheckedChange={lambda (v: bool) {
                if saving {
                    return;
                }
                if v {
                    openerRef.current = document.activeElement;
                    asking = True;
                } else {
                    launch(flip(False));
                }
            }}
        />
        <ConsentDialog
            open={asking}
            saving={saving}
            onOpenChange={lambda (o: bool) { asking = o; }}
            onConfirm={lambda { flip(True) }}
            onClosed={giveBack}
        />
    </div>;
}
