impl KeyNeeded(text: str, onGoKeys: Callable[[], any]) -> JsxElement {
    return <div
        className="flex flex-wrap items-center gap-3 rounded-md border border-dashed border-ai bg-ai-wash p-3 text-ui"
    >
        <span className="min-w-[240px] flex-1">{text}</span>
        <Button type="button" variant="outline" tabIndex={0} onClick={lambda { onGoKeys() }}>
                Add an API key
            </Button>
    </div>;
}
