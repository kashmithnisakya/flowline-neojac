impl Markdown(text: str, className: str = "") -> JsxElement {
    return <div data-prose="true" className={cn(PROSE, className)}>
        <ReactMarkdown remarkPlugins={[remarkGfm]}>{text}</ReactMarkdown>
    </div>;
}
