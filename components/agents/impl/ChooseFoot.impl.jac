impl ChooseFoot(label: str, off: bool, onCancel: Callable[[], any]) -> JsxElement {
    return <div
        className="flex justify-end gap-2 px-6 pb-6 max-md:px-4 max-md:pb-[calc(1rem+env(safe-area-inset-bottom))]"
    >
        <Button
            type="button"
            variant="ghost"
            onClick={lambda { onCancel() }}
        >Cancel</Button>
        <Button type="submit" aria-disabled={off} className="aria-disabled:opacity-50">
            {label}
        </Button>
    </div>;
}
