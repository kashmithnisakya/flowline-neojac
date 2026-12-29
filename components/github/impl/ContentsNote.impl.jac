impl ContentsNote(contents: str) -> JsxElement {
    title = "The GitHub App may read code here, not change it"
        if contents == "read"
        else "The GitHub App has no access to code here";
    effect = "A coding run that may change files is skipped. Other runs and the chat "
        "still clone the repository."
        if contents == "read"
        else "A coding run that may change files is skipped, and other runs clone only "
            "public repositories.";
    return <div
        className="surface flex items-start gap-2 p-3"
        data-contents-note={contents}
    >
        <LockIcon size={16} className="mt-0.5 shrink-0 text-subtle" />
        <div className="min-w-0 space-y-0.5">
            <div className="text-ui font-medium">{title}</div>
            <p className="text-meta text-muted-foreground">{effect}</p>
            <p className="text-meta text-muted-foreground">
                An owner of the GitHub account accepts Contents: read and write under GitHub Apps in the account's settings on GitHub. If no request waits there, whoever runs this server gives the App that permission first.
            </p>
        </div>
    </div>;
}
