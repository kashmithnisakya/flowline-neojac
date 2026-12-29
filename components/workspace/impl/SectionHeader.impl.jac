impl SectionHeader(
    id: str, title: str, help: str = "", count: str = "", actions: any = None
) -> JsxElement {
    return <div className="flex flex-col pb-3">
        <div className="flex flex-wrap items-start gap-x-4 gap-y-3">
            <div className="flex min-h-7 min-w-0 flex-1 items-baseline gap-2">
                <h2 id={id} className="page-title">{title}</h2>
                {
                    if count {
                        <span key="count" className="num text-ui text-text-tertiary">
                            {count}
                        </span>
                    }
                }
            </div>
            {
                if actions {
                    <div
                        key="actions"
                        className="flex w-full flex-wrap items-center gap-2 max-lg:gap-y-4 sm:w-auto"
                    >{actions}</div>
                }
            }
        </div>
        {
            if help {
                <p key="help" className="page-subtitle mt-0.5 text-pretty">{help}</p>
            }
        }
    </div>;
}
