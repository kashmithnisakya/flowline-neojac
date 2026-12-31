impl ChatDock(
    open: bool = False,
    onOpenChange: Callable[[bool], any] = None,
    docked: bool = False,
    narrow: bool = False,
) -> JsxElement {
    has chat: ChatView | None = None,
        rows: list[RunEventView] = [],
        draft: str = "",
        withRepo: bool = False,
        listing: bool = False,
        chats: list[ChatLine] = [],
        listed: bool = False,
        sending: bool = False,
        needsKey: bool = chatNeedsKey(),
        tick: int = 0,
        heldRef: Ref[any] = Ref({"id": "", "seq": 0, "rows": []}),
        logRef: Ref[any] = Ref(),
        panelRef: Ref[any] = Ref();

    state = chatState(chat);
    chatId = chat.id if chat else "";
    def adopt(view: ChatView, fresh: list[RunEventView], again: bool) {
        held = heldRef.current;
        merged = mergeEvents([] if again else held["rows"], fresh);
        top = merged[len(merged) - 1].seq if len(merged) > 0 else 0;
        heldRef.current = {
            "id": view.id,
            "seq": max(top, 0 if again else held["seq"]),
            "rows": merged,
        };
        rows = merged;
        chat = view;
        keepChat(view.id);
    }
    async def loadChat(wanted: str) {
        got: list[RunEventView] = [];
        page = await chatAfter(wanted, 0);
        while page is not None {
            got = got + page.rows;
            if not page.has_more {
                adopt(page.chat, got, True);
                return;
            }
            page = await chatAfter(wanted, page.last_seq);
        }
        keepChat("");
    }
    async def poll {
        held = heldRef.current;
        page = await chatAfter(held["id"], held["seq"]);
        if page is not None and heldRef.current["id"] == page.chat.id {
            adopt(page.chat, page.rows, False);
            if changedTasks(page.rows) {
                tellTasksChanged();
            }
        }
        tick = tick + 1;
    }
    def focusComposer {
        box: any = document.querySelector("[data-chat-input]");
        if box and not narrow {
            box.focus();
        }
    }
    def newChat {
        heldRef.current = {"id": "", "seq": 0, "rows": []};
        chat = None;
        rows = [];
        listing = False;
        withRepo = False;
        keepChat("");
    }
    async def send {
        text = draft.strip();
        if not text or sending {
            return;
        }
        sending = True;
        reply = await (
            sendChat(chatId, text)
                if chatId
                else startChat(text, currentProject(), withRepo)
        );
        sending = False;
        made = reply.chat;
        if not reply.ok or made is None {
            toast.error(reply.message);
            return;
        }
        draft = "";
        adopt(made, [], False);
        tick = tick + 1;
    }
    async def stop {
        stopped = await stopChat(chatId);
        left = stopped.chat;
        if left is not None {
            adopt(left, [], False);
        }
    }
    async def showHistory {
        listing = not listing;
        if listing {
            chats = await listChats();
            listed = True;
        }
    }
    def closePanel {
        if onOpenChange {
            launch(onOpenChange(False));
        }
    }

    useEffect(
        lambda -> any {
            wanted = keptChat();
            if open and chat is None and wanted {
                launch(loadChat(wanted));
            }
            timer: any = window.setTimeout(lambda { focusComposer(); }, 30)
                if open and docked
                else 0;
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [open],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if open and chatId and (state == "starting" or state == "answering") {
                timer = window.setTimeout(lambda { launch(poll()); }, POLL_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [open, chatId, state, tick],
    );
    useEffect(
        lambda {
            el = logRef.current;
            if el {
                el.scrollTop = el.scrollHeight;
            }
        },
        [rows, chat, open, listing],
    );
    useEffect(
        lambda -> any {
            onKey = lambda (e: any) {
                panel: any = panelRef.current;
                if docked
                    and open
                    and e.key == "Escape"
                    and panel
                    and panel.contains(document.activeElement)
                {
                    closePanel();
                }
            };
            onAsk = lambda (e: any) {
                detail: dict[str, any] = e.detail or {};
                prompt = str(detail["prompt"] or "") if "prompt" in detail else "";
                if prompt {
                    newChat();
                    draft = prompt;
                }
                window.setTimeout(lambda { focusComposer(); }, 30);
            };
            window.addEventListener("keydown", onKey);
            window.addEventListener(CHAT_EVENT, onAsk);
            return lambda {
                window.removeEventListener("keydown", onKey);
                window.removeEventListener(CHAT_EVENT, onAsk);
            };
        },
        [open, docked],
    );

    useEffect(
        lambda -> any {
            w: any = window;
            onView = lambda (e: any) { needsKey = chatNeedsKey(); };
            w.addEventListener("flowline:workspace", onView);
            return lambda { w.removeEventListener("flowline:workspace", onView); };
        },
        [],
    );

    if docked and not open {
        return <span hidden={True} />;
    }
    turns = chatTurns(chat, rows) if chat else [];
    project = "";
    wantedProject = chat.project_id if chat else currentProject();
    for p in cachedProjects() {
        if jid(p) == wantedProject {
            project = p.name;
        }
    }
    heading = chat.title if chat and chat.title else "Chat";
    titleClass = "truncate text-ui font-semibold";
    title: any = <h2 id="chat-title" className={titleClass}>{heading}</h2>;
    if not docked {
        title = <SheetTitle className={titleClass}>{heading}</SheetTitle>;
    }
    agent = codingAgent((chat.agent if chat else "") or "claude")
        + " · "
        + modelShort((chat.model if chat else "") or ROLE_AGENT_MODEL);
    head = <ChatHead
        title={title}
        working={state == "starting" or state == "answering"}
        listing={listing}
        roomy={narrow}
        onHistory={lambda { launch(showHistory()); }}
        onNew={lambda {
            newChat();
            window.setTimeout(lambda { focusComposer(); }, 30);
        }}
        onClose={closePanel}
    />;
    body = <div
        ref={logRef}
        className="min-h-0 flex-1 overflow-y-auto px-4 py-4 text-ui leading-relaxed"
        aria-live="polite"
    >
        {
            if listing {
                <ChatHistory
                    key="list"
                    chats={chats}
                    loaded={listed}
                    current={chatId}
                    agent={agent}
                    onPick={lambda (picked: str) {
                        listing = False;
                        launch(loadChat(picked));
                    }}
                />
            } else {
                <ChatLog
                    key="log"
                    turns={turns}
                    state={state}
                    project={project}
                    repo={chat.repo if chat else ""}
                    roomy={narrow}
                    onStop={lambda { launch(stop()); }}
                    onSuggest={lambda (q: str) {
                        draft = q;
                        window.setTimeout(lambda { focusComposer(); }, 30);
                    }}
                    needsKey={needsKey}
                    onKey={lambda { openAgentKey("anthropic"); }}
                />
            }
        }
    </div>;
    foot = <ChatComposer
        draft={draft}
        busy={sending or state == "starting" or state == "answering"}
        fresh={chat is None}
        withRepo={withRepo}
        onDraft={lambda (v: str) { draft = v; }}
        onRepo={lambda (v: bool) { withRepo = v; }}
        onSend={send}
    />;
    if docked {
        return <aside
            ref={panelRef}
            data-chat-panel="docked"
            aria-labelledby="chat-title"
            className="sticky top-0 z-30 flex h-dvh w-[360px] shrink-0 flex-col self-start border-l bg-card"
        >{head}{body}{foot}</aside>;
    }
    return <Sheet
        open={open}
        onOpenChange={lambda (o: bool) {
            if onOpenChange {
                launch(onOpenChange(o));
            }
        }}
    >
        <SheetContent
            data-chat-panel="sheet"
            side={"bottom" if narrow else "right"}
            aria-describedby={None}
            onOpenAutoFocus={lambda (e: any) {
                e.preventDefault();
                focusComposer();
            }}
            className="gap-0 p-0 [&>[data-slot=sheet-close]]:hidden data-[side=bottom]:h-[100dvh] data-[side=right]:w-[400px] data-[side=right]:sm:max-w-[400px]"
        >{head}{body}{foot}</SheetContent>
    </Sheet>;
}
