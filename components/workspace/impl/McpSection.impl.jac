impl McpSection -> JsxElement {
    has tokens: list[AccessTokenView] = [],
        loading: bool = True,
        dialogOpen: bool = False,
        draftName: str = "",
        draftScope: str = "read",
        made: str = "",
        busy: bool = False,
        revoking: AccessTokenView | None = None;

    async can with entry {
        await load();
    }

    async def load {
        try {
            result = await (root spawn ListAccessTokens());
            tokens = result.reports[0] if result.reports else [];
        } except Exception as e {
            toast.error("Could not load the access tokens");
        }
        loading = False;
    }
    async def create {
        name = draftName.strip();
        if not name or busy {
            return;
        }
        busy = True;
        try {
            result = await (root spawn CreateAccessToken(name=name, scope=draftScope));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                made = answer["token"];
                await load();
            } else {
                toast.error(
                    answer["message"] if answer else "Could not make that token"
                );
            }
        } except Exception as e {
            toast.error("Could not make that token");
        }
        busy = False;
    }
    async def revoke {
        target = revoking;
        if target is None or busy {
            return;
        }
        busy = True;
        try {
            await (root spawn RevokeAccessToken(token_id=target.id));
            revoking = None;
            await load();
            toast.success(target.name + " revoked");
        } except Exception as e {
            toast.error("Could not revoke that token");
        }
        busy = False;
    }
    def openCreate {
        draftName = "";
        draftScope = "read";
        made = "";
        dialogOpen = True;
    }

    w: any = window;
    address = str(w.location.origin) + "/mcp";
    return <SectionPanel
        section="mcp"
        title="MCP server"
        help="Tokens that let an AI client read this workspace, or read and change its tasks."
        count={"" if loading or len(tokens) == 0 else str(len(tokens))}
        flush={True}
    >
        <div>
            <SettingRow
                label="Address"
                hint="Give an AI client this address and one of the tokens below as its bearer token."
            >
                <div className="w-full sm:w-[320px]">
                    <CopyLine
                        value={address}
                        label="Copy the address"
                        said="Address copied"
                    />
                </div>
            </SettingRow>
            {
                if loading {
                    <div key="sk" className="border-t px-4 py-3">
                        <Skeleton className="h-8 w-full" />
                    </div>
                } elif len(tokens) == 0 {
                    <p
                        key="none"
                        className="border-t px-4 py-3 text-ui text-muted-foreground"
                    >
                        No tokens yet. Make one to let an AI client read this workspace, or read and change its tasks.
                    </p>
                } else {
                    <ul key="rows" className="border-t" aria-label="Access tokens">
                        {
                            for t in tokens {
                                <McpTokenRow
                                    key={t.id}
                                    token={t}
                                    onRevoke={lambda (row: AccessTokenView) { revoking = row; }}
                                />
                            }
                        }
                    </ul>
                }
            }
        </div>
        <AddRow label="New token" onAdd={openCreate} pad="px-4" />
        <McpTokenDialog
            open={dialogOpen}
            name={draftName}
            scope={draftScope}
            made={made}
            address={address}
            busy={busy}
            onName={lambda (v: str) { draftName = v; }}
            onScope={lambda (v: str) { draftScope = v; }}
            onCreate={create}
            onOpenChange={lambda (o: bool) {
                dialogOpen = o;
                if not o {
                    made = "";
                }
            }}
        />
        <ConfirmDialog
            open={revoking is not None}
            title={"Revoke " + (revoking.name if revoking is not None else "") + "?"}
            body="An AI client using this token loses access at once. This cannot be undone: make a new token to connect it again."
            confirmLabel="Revoke token"
            busy={busy}
            onConfirm={revoke}
            onOpenChange={lambda (o: bool) {
                if not o {
                    revoking = None;
                }
            }}
        />
    </SectionPanel>;
}
