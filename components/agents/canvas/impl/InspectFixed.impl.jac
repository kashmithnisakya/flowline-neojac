impl InspectFixed(lines: list[str]) -> JsxElement {
    return <div className="grid gap-2" data-inspect-fixed="true">
        <p className="text-ui font-medium">{lines[0] if len(lines) > 0 else ""}</p>
        {
            for (i, line) in enumerate(lines) {
                if i > 0 {
                    <p key={str(i)} className="text-ui text-muted-foreground">{line}</p>
                }
            }
        }
    </div>;
}
