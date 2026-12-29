impl askNewTask {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:new-task"));
}

impl titleGone -> bool {
    doc: any = document;
    bar: any = doc.querySelector("[data-phone-bar]");
    floor = float(bar.getBoundingClientRect().bottom) if bar else 48.0;
    for h in doc.querySelectorAll("main h1") {
        if h.checkVisibility() {
            return float(h.getBoundingClientRect().bottom) <= floor;
        }
    }
    return True;
}

impl PhoneHeader(
    path: str,
    title: str,
    orgName: str,
    account: str,
    themeChoice: str,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement {
    has folded: bool = True;

    useEffect(
        lambda -> any {
            w: any = window;
            watch: any = None;
            check: any = lambda { folded = titleGone(); };
            w.addEventListener("scroll", check, {"passive": True});
            main: any = document.querySelector("main");
            if main and w.ResizeObserver {
                watch = new(w.ResizeObserver, check);
                watch.observe(main);
            }
            check();
            return lambda {
                w.removeEventListener("scroll", check);
                if watch {
                    watch.disconnect();
                }
            };
        },
        [path],
    );

    return <header
        data-phone-bar="true"
        className="sticky top-0 z-40 flex h-(--phone-bar) items-center border-b material pr-1 pl-4 sm:pr-4 sm:pl-6 lg:hidden"
    >
        <div className="flex min-w-0 flex-1 items-center gap-2 pr-2">
            {
                if path in SCOPED {
                    <PhoneProject key="project" />
                } else {
                    <>
                        <Link
                            to="/board"
                            aria-label={(orgName or "flowline") + " home"}
                        ><Mark /></Link>
                        <span
                            data-phone-title="true"
                            data-folded={"true" if folded else "false"}
                            aria-hidden={None if folded else "true"}
                            className="phone-title min-w-0 flex-1 truncate text-section font-semibold"
                        >{title}</span>
                    </>
                }
            }
        </div>
        <button
            type="button"
            aria-label="Search or jump"
            title={keyHint("Search or jump", "mod+K")}
            className={BUTTON}
            onClick={onSearch}
        ><PageIcon name="search" size={18} /></button>
        {
            if path == "/board" {
                <button
                    key="new"
                    type="button"
                    aria-label="New task"
                    title={keyHint("New task", "N")}
                    className="inline-flex size-11 shrink-0 items-center justify-center"
                    onClick={askNewTask}
                >
                    <span
                        className="inline-flex size-8 items-center justify-center rounded-md bg-primary text-primary-foreground"
                    ><PageIcon name="new-task" size={18} /></span>
                </button>
            }
        }
        <WorkspaceMenu
            orgName={orgName}
            account={account}
            themeChoice={themeChoice}
            mod=""
            onTheme={onTheme}
            onSignOut={onSignOut}
        />
    </header>;
}
