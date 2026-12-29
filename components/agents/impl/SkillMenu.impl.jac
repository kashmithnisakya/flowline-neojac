impl SkillMenu(agent: AgentView, onReplace: Callable[[str], any]) -> JsxElement {
    has fileRef: Ref[any] = Ref(None),
        wroteRef: Ref[bool] = Ref(False);

    async def take(e: any) {
        picker: any = e.target;
        said = await readSkill(picker.files[0]) if len(picker.files) > 0 else "";
        picker.value = "";
        if said {
            onReplace(said);
        } else {
            toast.error("That file holds no text, or it is too big for a skill file");
        }
    }

    return <>
        <input
            ref={fileRef}
            type="file"
            accept=".md,.markdown,.txt,text/markdown,text/plain"
            aria-label={"A Markdown file for " + agent.name}
            hidden={True}
            onChange={lambda (e: any) { launch(take(e)); }}
        />
        <DropdownMenu>
            <DropdownMenuTrigger asChild={True}>
                <Button
                    variant="outline"
                    size="icon"
                    aria-label="More for this skill file"
                ><PageIcon name="more" size={16} /></Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent
                align="end"
                collisionPadding={16}
                className="w-60"
                onCloseAutoFocus={lambda (e: any) {
                    if wroteRef.current {
                        e.preventDefault();
                        wroteRef.current = False;
                        onReplace(agent.starting);
                    }
                }}
            >
                <DropdownMenuItem onSelect={lambda { fileRef.current.click(); }}>
                        Replace with a .md file
                    </DropdownMenuItem>
                <DropdownMenuItem
                    onSelect={lambda { downloadSkill(agent.name, agent.prompt); }}
                >
                        Download as a .md file
                    </DropdownMenuItem>
                {
                    if agent.prompt != agent.starting {
                        <DropdownMenuSeparator key="line" />
                    }
                }
                {
                    if agent.prompt != agent.starting {
                        <DropdownMenuItem
                            key="back"
                            onSelect={lambda { wroteRef.current = True; }}
                        >Go back to Flowline's version</DropdownMenuItem>
                    }
                }
            </DropdownMenuContent>
        </DropdownMenu>
    </>;
}
