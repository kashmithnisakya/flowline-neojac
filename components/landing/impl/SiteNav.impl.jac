impl SiteNav(loggedIn: bool) -> JsxElement {
    has menuOpen: bool = False;

    href = "/board" if loggedIn else "/login?mode=signup";
    full = "Go to your board" if loggedIn else "Create your workspace";
    short = "Go to your board" if loggedIn else "Create workspace";
    return <header>
        <div className="lp-wrap flex items-center gap-6 py-4">
            <a href="/" aria-label="Flowline home" className="shrink-0 rounded-sm">
                <Wordmark />
            </a>
            <nav
                aria-label="Page sections"
                className="hidden items-center gap-6 text-reading md:flex"
            >
                {
                    for s in SECTIONS {
                        <a key={s[1]} href={s[1]} className={NAV_LINK}>{s[0]}</a>
                    }
                }
                <a
                    href={DOCS_URL}
                    target="_blank"
                    rel="noopener noreferrer"
                    className={NAV_LINK}
                >
                        Docs
                    </a>
            </nav>
            <div className="ml-auto flex items-center gap-2">
                {
                    if not loggedIn {
                        <Button
                            key="signin"
                            asChild={True}
                            variant="ghost"
                            className="hidden text-ui md:inline-flex"
                        ><a href="/login">Sign in</a></Button>
                    }
                }
                <Button asChild={True} variant="ghost" className="text-ui md:hidden">
                    <a href={href}>
                        <span className="sm:hidden">{short}</span>
                        <span className="hidden sm:inline">{full}</span>
                    </a>
                </Button>
                <Button asChild={True} className="hidden text-ui md:inline-flex">
                    <a href={href}>{full}</a>
                </Button>
                <Button
                    variant="ghost"
                    size="icon"
                    className="md:hidden"
                    aria-label="Menu"
                    title="Menu"
                    aria-expanded={menuOpen}
                    aria-controls="site-menu"
                    onClick={lambda { menuOpen = not menuOpen; }}
                >
                    <svg
                        width={16}
                        height={16}
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={2}
                        strokeLinecap="round"
                        aria-hidden="true"
                    >
                        <path
                            d={"M18 6 6 18M6 6l12 12" if menuOpen else "M4 7h16M4 12h16M4 17h16"}
                        />
                    </svg>
                </Button>
            </div>
        </div>
        {
            if menuOpen {
                <SiteMenu
                    key="menu"
                    loggedIn={loggedIn}
                    onClose={lambda { menuOpen = False; }}
                />
            }
        }
    </header>;
}
