impl KeyNeeded(text: str, onGoKeys: Callable[[], any]) -> JsxElement {
    return <div
        data-setup-note="true"
        className="surface flex flex-wrap items-center gap-3 border-warning/60 p-3 text-sm"
    >
        <WarnIcon size={16} className="shrink-0 text-warning" />
        <span className="min-w-[240px] flex-1">{text}</span>
        <Button type="button" variant="outline" tabIndex={0} onClick={lambda { onGoKeys() }}>
                Add an API key
            </Button>
    </div>;
}
