impl ConnectCard(
    starting: bool, missing: list[str], coding: bool, onInstall: Callable[[], any]
) -> JsxElement {
    blocked = len(missing) > 0;
    return <div
        className="surface grid gap-8 p-6 md:grid-cols-[minmax(0,1.1fr)_minmax(0,1fr)] md:gap-0 md:p-0"
    >
        <div className="flex flex-col items-start gap-4 md:p-6">
            <IconGithub size={28} className="text-foreground" />
            <h2 className="font-display text-page leading-snug font-bold">
                    Keep the board in step with GitHub
                </h2>
            <ul className="flex list-disc flex-col gap-1.5 pl-5 text-reading">
                <li>Import a repository's issues as tasks in a project.</li>
                <li>Link a card to its issue or pull request.</li>
                <li>
                        Let a merged pull request move its card to Done, if you want it.
                    </li>
            </ul>
            {
                if blocked {
                    <p key="gap" className="text-ui text-muted-foreground">
                        GitHub is not set up on this server yet. Ask whoever runs your Flowline instance to finish the GitHub App setup.
                    </p>
                }
            }
            <div className="flex flex-wrap items-center gap-3">
                <Button onClick={onInstall} disabled={starting or blocked}>
                    {
                        if starting {
                            <Spinner key="sp" />
                        } else {
                            <IconGithub key="mark" size={16} />
                        }
                    }
                    {"Opening GitHub…" if starting else "Connect GitHub"}
                </Button>
                <span className="text-meta text-subtle">
                        You choose which repositories on GitHub.
                    </span>
            </div>
        </div>
        <ConnectScopes coding={coding} />
    </div>;
}
