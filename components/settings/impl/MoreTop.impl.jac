impl MoreTop -> JsxElement {
    active = cachedAiOpen();
    return <div className="surface divide-y bg-bg-elevated" data-more-top="true">
        <Link to="/ai" className={MORE_ROW}>
            <AiMark running={active > 0} />
            <span className="flex-1">Agents</span>
            {
                if active > 0 {
                    <span key="n" className="num text-ui text-text-tertiary">
                        {str(active) + " active"}
                    </span>
                }
            }
            <PageIcon name="forward" className="text-text-tertiary" />
        </Link>
        <a href={DOCS_URL} target="_blank" rel="noreferrer" className={MORE_ROW}>
            <PageIcon name="help" className="text-text-tertiary" />
            <span className="flex-1">Help and docs</span>
            <span aria-hidden="true" className="text-ui text-text-tertiary">↗</span>
        </a>
    </div>;
}
