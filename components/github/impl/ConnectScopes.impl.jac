impl ConnectScopes(coding: bool) -> JsxElement {
    rows = PERMISSIONS if coding else PERMISSIONS[:4];
    return <div className="border-t pt-6 md:border-t-0 md:border-l md:p-6">
        <h3 className="text-ui font-semibold">
                What Flowline will be able to do
            </h3>
        <ul className="mt-2 flex flex-col">
            {
                for row in rows {
                    <li
                        key={row[1]}
                        className="flex items-start gap-2 border-b py-3 text-ui last:border-b-0"
                    >
                        {
                            if row[0] == "write" {
                                <IconLock
                                    key="lock"
                                    className="mt-0.5 shrink-0 text-subtle"
                                />
                            } else {
                                <IconCheck
                                    key="check"
                                    className="mt-0.5 shrink-0 text-subtle"
                                />
                            }
                        }
                        <span>{row[1]}</span>
                    </li>
                }
            }
        </ul>
        <p className="num mt-3 text-meta text-subtle" data-github-scopes>
            {SCOPES[1] if coding else SCOPES[0]}
        </p>
        <p className="mt-1.5 text-meta text-muted-foreground">
                Flowline stores the installation id, never a token.
            </p>
    </div>;
}
