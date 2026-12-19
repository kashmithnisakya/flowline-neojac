impl SectionHeader(
    id: str, title: str, help: str = "", count: str = "", actions: any = None
) -> JsxElement {
    return <div className="flex flex-wrap items-end gap-x-4 gap-y-3 pb-3">
        <div className="min-w-0 flex-1 basis-[260px]">
            <div className="flex items-baseline gap-2">
                <h2 id={id} className="page-title">{title}</h2>
                {
                    if count {
                        <span key="count" className="num text-[13px] text-text-tertiary">
                            {count}
                        </span>
                    }
                }
            </div>
            {
                if help {
                    <p key="help" className="page-subtitle mt-0.5 text-pretty">{help}</p>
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
    </div>;
}
