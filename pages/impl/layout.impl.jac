impl layout -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        orgName: str = cachedOrgName(),
        account: str = cachedAccount(),
        themeChoice: str = "system",
        paletteOpen: bool = False,
        chatOpen: bool = False,
        keysOpen: bool = False,
        wide: bool = False,
        narrow: bool = False,
        settingsOpen: bool = False,
        settingsSection: str = "",
        settingsAsk: str = "",
        newProjectOpen: bool = False,
        chatOver: bool = False,
        prevPath: Ref[any] = Ref(),
        popped: Ref[any] = Ref();

    can with [chatOpen] entry {
        tellChatShown(chatOpen);
    }

    async can with entry {
        applyTheme(getThemePref());
        watchTheme();
        themeChoice = getThemePref();
        if loggedIn {
            await loadMe();
        }
    }

    async def loadMe {
        try {
            data: any = await fetchMe();
            if not jacIsLoggedIn() {
                if window.location.pathname not in PUBLIC_PATHS {
                    navigate("/login");
                }
                return;
            }
            profile: any = data["profile"] if data["profile"] else {};
            name = str(profile["org_name"]) if profile["org_name"] else "";
            if name {
                orgName = name;
                rememberOrgName(name);
            }
            idents: list[any] = data["identities"] if data["identities"] else [];
            who = "";
            for ident in idents {
                if not who and ident["type"] == "email" and ident["value"] {
                    who = str(ident["value"]);
                }
            }
            for ident in idents {
                if not who and ident["value"] {
                    who = str(ident["value"]);
                }
            }
            for ident in idents {
                if not who and ident["provider"] {
                    provider = str(ident["provider"]);
                    who = "Signed in with " + provider[:1].upper() + provider[1:];
                }
            }
            account = who;
            rememberAccount(who);
        } except Exception as e {
            return;
        }
    }
    async def logout {
        await signOut();
    }
    def pickTheme(pref: str) {
        setThemePref(pref);
        themeChoice = pref;
    }
    def showSettings(section: str, ask: str) {
        if ask == "new" and sectionNamed(section) == "projects" {
            newProjectOpen = True;
            return;
        }
        settingsSection = sectionNamed(section) if section else "";
        settingsAsk = ask;
        settingsOpen = True;
    }
    def pickSection(section: str) {
        settingsSection = section;
        if section and onSettingsAddress() {
            blank: dict[str, any] = {};
            window.history.replaceState(blank, "", "/workspace?tab=" + section);
        }
    }
    def shutSettings(o: bool) {
        settingsOpen = o;
        if o {
            return;
        }
        settingsAsk = "";
        chatOver = False;
        leaveSettingsAddress();
    }
    def leaveSettingsAddress {
        if onSettingsAddress() {
            w: any = window;
            held: any = w.history.state;
            if held and getattr(held, "idx", 0) {
                w.history.back();
            } else {
                blank: dict[str, any] = {};
                w.history.replaceState(blank, "", "/overview");
                w.dispatchEvent(new(w.PopStateEvent, "popstate"));
            }
        }
    }
    def shutNewProject(o: bool) {
        newProjectOpen = o;
        if not o and not settingsOpen {
            leaveSettingsAddress();
        }
    }
    def openCreated(projectId: str) {
        newProjectOpen = False;
        settingsOpen = False;
        settingsAsk = "";
        chatOver = False;
        pickProject(projectId);
        navigate("/board");
    }
    def flipChatPanel {
        if settingsOpen and wide {
            if chatOpen and chatOver {
                chatOpen = False;
                chatOver = False;
            } else {
                chatOver = True;
                chatOpen = True;
            }
            return;
        }
        chatOpen = not chatOpen;
    }

    loc = useLocation();
    path = str(loc.pathname);
    useEffect(
        lambda -> any {
            w: any = window;
            onPop = lambda (e: any) { popped.current = True; };
            w.addEventListener("popstate", onPop, True);
            return lambda { w.removeEventListener("popstate", onPop, True); };
        },
        [],
    );
    useLayoutEffect(
        lambda {
            wasPop = popped.current;
            popped.current = False;
            if prevPath.current
                and prevPath.current != path
                and not wasPop
                and not loc.hash
            {
                w: any = window;
                w.scrollTo({"top": 0, "left": 0, "behavior": "instant"});
            }
        },
        [path, str(loc.search)],
    );
    useEffect(
        lambda {
            if path in SETTINGS_PATHS
                and loggedIn
                and not backToSetup(path, str(loc.search))
            {
                params: any = new(window.URLSearchParams, str(loc.search));
                if str(params.get("tab") or "") in MOVED_TABS {
                    navigate("/ai?tab=settings", {"replace": True});
                } else {
                    wanted = askedSettings(path, str(loc.search));
                    showSettings(wanted, "new" if params.get("new") else "");
                }
            }
        },
        [path, str(loc.search)],
    );
    useEffect(
        lambda {
            if path not in SETTINGS_PATHS {
                settingsOpen = False;
                settingsAsk = "";
                chatOver = False;
            }
        },
        [path],
    );
    useEffect(
        lambda -> any {
            w: any = window;
            if loggedIn {
                w.addEventListener("click", settingsLink, True);
            }
            return lambda { w.removeEventListener("click", settingsLink, True); };
        },
        [loggedIn],
    );
    useEffect(
        lambda {
            if prevPath.current == "/setup" and path != "/setup" {
                launch(loadMe());
            }
            prevPath.current = path;
        },
        [path],
    );

    chrome = loggedIn and path not in PUBLIC_PATHS;
    app = chrome and path != "/setup";
    title = "Setup" if path == "/setup" else "";
    for p in NAV_PAGES {
        if isCurrent(path, p["to"]) {
            title = p["label"];
        }
    }
    if path in SETTINGS_PATHS {
        title = "Overview";
    }
    mod = modKey();
    openPalette = lambda { paletteOpen = True; };
    toggleChat = lambda { flipChatPanel(); };
    showKeys = lambda (force: bool) { keysOpen = force or not keysOpen; };

    if path not in PUBLIC_PATHS and not jacIsLoggedIn() {
        return <Navigate to="/login" replace={True} />;
    }
    if not chrome {
        return <div className="min-h-screen bg-background text-foreground">
            <Outlet />
            <Toasts narrow={narrow} sheet={False} docked={False} tabBar={False} />
        </div>;
    }
    if not app {
        return <div className="min-h-screen bg-background text-foreground">
            <SetupBar orgName={orgName} account={account} onSignOut={logout} />
            <main className="px-4 pt-6 pb-6 sm:px-6 lg:px-8 lg:pt-8"><Outlet /></main>
            <Toasts narrow={narrow} sheet={False} docked={False} tabBar={False} />
        </div>;
    }
    return <div className="flex min-h-screen items-start bg-background text-foreground">
        <Sidebar
            path={path}
            orgName={orgName}
            account={account}
            themeChoice={themeChoice}
            mod={mod}
            settingsOpen={settingsOpen}
            onSearch={openPalette}
            onTheme={pickTheme}
            onSignOut={logout}
        />
        <div className="min-w-0 flex-1">
            <PhoneHeader
                path={path}
                title={title}
                orgName={orgName}
                account={account}
                themeChoice={themeChoice}
                onSearch={openPalette}
                onTheme={pickTheme}
                onSignOut={logout}
            />
            <main
                className="px-4 pt-4 pb-[calc(5rem+env(safe-area-inset-bottom))] sm:px-6 lg:px-6 lg:pb-12"
            >
                <div
                    key={path}
                    className="animate-in fade-in duration-150 motion-reduce:animate-none"
                ><Outlet /></div>
            </main>
        </div>
        <ChatDock
            open={chatOpen}
            onOpenChange={lambda (o: bool) {
                chatOpen = o;
                if not o {
                    chatOver = False;
                }
            }}
            docked={wide and not chatOver}
            narrow={narrow}
        />
        <TabBar
            path={path}
            chatOpen={chatOpen}
            settingsOpen={settingsOpen}
            onChat={toggleChat}
        />
        <SettingsWindow
            open={settingsOpen}
            section={settingsSection}
            ask={settingsAsk}
            narrow={narrow}
            account={account}
            onOpenChange={shutSettings}
            onSection={pickSection}
            onAsked={lambda { settingsAsk = ""; }}
            onSignOut={logout}
        />
        <NewProject
            open={newProjectOpen}
            onOpenChange={shutNewProject}
            onCreated={openCreated}
        />
        <CommandPalette
            open={paletteOpen}
            onOpenChange={lambda (o: bool) { paletteOpen = o; }}
        />
        <KeyboardSheet
            open={keysOpen}
            onOpenChange={lambda (o: bool) { keysOpen = o; }}
        />
        <Shortcuts
            onPalette={openPalette}
            onChat={toggleChat}
            onKeys={showKeys}
            onSettings={lambda { showSettings("", ""); }}
        />
        <ChromeEvents
            onRenamed={lambda (name: str) {
                orgName = name;
                rememberOrgName(name);
            }}
            onTheme={lambda { themeChoice = getThemePref(); }}
            onChat={lambda { chatOpen = True; }}
            onFlip={toggleChat}
            onSettings={showSettings}
            onWide={lambda (v: bool) { wide = v; }}
            onNarrow={lambda (v: bool) { narrow = v; }}
        />
        <Toasts
            narrow={narrow}
            sheet={chatOpen and not wide}
            docked={chatOpen and wide}
            tabBar={True}
        />
    </div>;
}
