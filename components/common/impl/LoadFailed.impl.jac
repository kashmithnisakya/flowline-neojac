impl leaveIfSignedOut {
    forgetMe();
    if not (await checkSession()) {
        window.location.href = "/login";
    }
}

impl recovering(kind: str, onRetry: any) -> Callable[[], None] {
    w: any = window;
    if kind == "refused" {
        launch(leaveIfSignedOut());
    }
    if kind != "offline" or not onRetry {
        return lambda {};
    }
    again = lambda (e: any) { launch(onRetry()); };
    w.addEventListener("online", again);
    if w.navigator.onLine {
        launch(onRetry());
    }
    return lambda { w.removeEventListener("online", again); };
}

impl useRecovery(kind: str, onRetry: any) -> bool {
    has undo: Ref[any] = Ref();

    can with [kind] entry {
        undo.current = recovering(kind, onRetry);
    }

    can with [kind] exit {
        if undo.current {
            undo.current();
        }
    }

    return kind == "offline" and bool(onRetry);
}

impl FailureActions(
    kind: str, onRetry: any, retrying: bool, outHref: str, outLabel: str
) -> JsxElement {
    if kind == "offline" and onRetry {
        return <p
            className="flex items-center gap-2 text-meta text-muted-foreground"
        ><Spinner />
            Waiting for your connection
        </p>;
    }
    wayOut = bool(outHref) and (offersWayOut(kind) or not onRetry);
    return <div className="flex flex-wrap items-center justify-center gap-2">
        {
            if onRetry {
                <Button
                    key="retry"
                    variant="outline"
                    size="sm"
                    disabled={retrying}
                    onClick={lambda { onRetry() }}
                >
                    {
                        if retrying {
                            <Spinner key="sp" />
                        }
                    }
                    {"Retrying…" if retrying else "Try again"}
                </Button>
            }
        }
        {
            if wayOut {
                <Button
                    key="out"
                    variant={"ghost" if onRetry else "outline"}
                    size="sm"
                    asChild={True}
                ><a href={outHref}>{outLabel}</a></Button>
            }
        }
    </div>;
}

impl PlainFailed(
    title: str, kind: str, onRetry: any, retrying: bool, offline: bool
) -> JsxElement {
    return <div
        data-load-failed="plain"
        role="alert"
        className="surface flex flex-col gap-6 rounded-xl p-4 sm:p-8"
    >
        <div>
            <h1 className="text-page font-semibold tracking-[-0.02em]">{title}</h1>
            <p className="mt-1 text-reading text-text-secondary">{failureText(kind)}</p>
        </div>
        {
            if offline {
                <p
                    key="wait"
                    className="flex items-center gap-2 text-ui text-text-secondary"
                ><Spinner />
                    Waiting for your connection
                </p>
            } else {
                <Button
                    key="retry"
                    disabled={retrying}
                    className="h-10 w-full font-semibold"
                    onClick={lambda { onRetry() }}
                >
                    {
                        if retrying {
                            <Spinner key="sp" />
                        }
                    }
                    {"Retrying…" if retrying else "Try again"}
                </Button>
            }
        }
    </div>;
}

impl LoadFailed(
    title: str,
    kind: str = "server",
    detail: str = "",
    onRetry: Callable[[], any] = None,
    retrying: bool = False,
    outHref: str = "/board",
    outLabel: str = "Open the board",
    plain: bool = False,
) -> JsxElement {
    offline = useRecovery(kind, onRetry);
    if plain {
        return <PlainFailed
            title={title}
            kind={kind}
            onRetry={onRetry}
            retrying={retrying}
            offline={offline}
        />;
    }
    return <div
        className={PANEL + " " + (PANEL_OFFLINE if offline else PANEL_ERROR)}
        role="alert"
    >
        {
            if offline {
                <OfflineIcon key="off" size={28} className="text-warning" />
            } else {
                <WarnIcon key="warn" size={28} className="text-destructive" />
            }
        }
        <div>
            <p className="text-reading font-semibold">{title}</p>
            <p className="mx-auto mt-1 max-w-md text-reading text-muted-foreground">
                {detail or failureText(kind)}
            </p>
        </div>
        <FailureActions
            kind={kind}
            onRetry={onRetry}
            retrying={retrying}
            outHref={outHref}
            outLabel={outLabel}
        />
    </div>;
}

impl StaleDataStrip(
    since: str = "",
    kind: str = "server",
    onRetry: Callable[[], any] = None,
    retrying: bool = False,
    title: str = "Could not refresh.",
) -> JsxElement {
    offline = useRecovery(kind, onRetry);
    return <div
        className="flex flex-wrap items-center gap-x-3 gap-y-1 rounded-lg border border-warning/40 bg-warning/10 px-3 py-2 text-meta animate-in fade-in slide-in-from-top-1"
        role="status"
    >
        {
            if offline {
                <OfflineIcon key="off" size={14} className="shrink-0 text-warning" />
            } else {
                <WarnIcon key="warn" size={14} className="shrink-0 text-warning" />
            }
        }
        <span className="font-medium">{"You are offline." if offline else title}</span>
        {
            if since {
                <span key="since" className="text-muted-foreground">
                    {"Showing data from " + since + "."}
                </span>
            }
        }
        {
            if offline {
                <span key="wait" className="ml-auto text-muted-foreground">
                    Refreshes when you are back
                </span>
            } elif onRetry {
                <button
                    key="retry"
                    type="button"
                    className="ml-auto font-semibold text-foreground underline-offset-2 hover:underline disabled:opacity-60"
                    disabled={retrying}
                    onClick={lambda { onRetry() }}
                >{"Retrying…" if retrying else "Retry"}</button>
            }
        }
    </div>;
}
