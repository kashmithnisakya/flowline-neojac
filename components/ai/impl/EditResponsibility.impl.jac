impl formOf(r: ResponsibilityView | None) -> dict[str, str] {
    if not r {
        return {"key": "", "instructions": "", "mode": "comment", "model": "", "enabled": "yes"};
    }
    return {
        "key": r.key,
        "instructions": r.instructions,
        "mode": r.mode,
        "model": r.model,
        "enabled": "yes" if r.enabled else "",
    };
}

impl EditResponsibility(
    open: bool,
    roleName: str,
    item: ResponsibilityView | None,
    steps: list[StepView],
    onOpenChange: Callable[[bool], any],
    onChanged: Callable[[], any],
    onClosed: Callable[[Event], any],
) -> JsxElement {
    has form: dict[str, str] = formOf(item),
        picked: list[str] = item.on_steps if item else [],
        saving: bool = False;

    def setField(name: str, value: str) {
        updated = {**form};
        updated[name] = value;
        form = updated;
    }
    def toggleStep(stepId: str) {
        if stepId in picked {
            picked = [p for p in picked if p != stepId];
        } else {
            picked = picked + [stepId];
        }
    }
    async def save {
        if saving or not item {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveResponsibility(
                    responsibility_id=item.id,
                    role_id=item.role_id,
                    key=form["key"],
                    enabled=form["enabled"] == "yes",
                    on_steps=picked,
                    instructions=form["instructions"],
                    mode=form["mode"],
                    model=form["model"],
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                onOpenChange(False);
                await onChanged();
                toast.success("Saved " + respName(form["key"]).lower() + " for " + roleName);
            } else {
                toast.error(answer["message"] if answer else "Could not save that");
            }
        } except Exception as e {
            toast.error("Could not save that");
        }
        saving = False;
    }
    async def remove {
        if saving or not item {
            return;
        }
        saving = True;
        try {
            await (root spawn DeleteResponsibility(responsibility_id=item.id));
            await onChanged();
            onOpenChange(False);
            toast.success("Removed " + respName(form["key"]).lower() + " from " + roleName);
        } except Exception as e {
            toast.error("Could not remove that");
        }
        saving = False;
    }

    return <ResponsibilityEditor
        open={open}
        editing={True}
        title={respName(form["key"]) + " for " + roleName}
        form={form}
        picked={picked}
        steps={steps}
        saving={saving}
        onField={setField}
        onToggleStep={toggleStep}
        onOpenChange={onOpenChange}
        onSave={save}
        onDelete={remove}
        onClosed={onClosed}
    />;
}
