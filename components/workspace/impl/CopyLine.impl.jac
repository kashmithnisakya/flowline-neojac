impl CopyLine(
    value: str, label: str, said: str = "Copied", wrap: bool = False
) -> JsxElement {
    def copy {
        try {
            navigator.clipboard.writeText(value);
            toast.success(said);
        } except Exception as e {
            toast.error("Could not reach the clipboard");
        }
    }

    return <div className="flex min-w-0 items-start gap-2">
        <code
            title={value}
            className={"num min-w-0 flex-1 rounded-md border bg-bg-hover px-2 py-1 text-ui " + ("break-all" if wrap else "truncate")}
        >{value}</code>
        <Button
            type="button"
            variant="outline"
            size="sm"
            aria-label={label}
            onClick={copy}
        >
            Copy
        </Button>
    </div>;
}
