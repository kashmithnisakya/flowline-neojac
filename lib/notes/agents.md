# agents

Agent setup on the client: a blank draft, what a duty template fills
in, the status a row shows and the node graph an agent starts on its canvas.
Pure data, no walker calls and nothing from the browser.

## draftOf

A saved agent as an editable draft, without a tool or duty that no longer
exists (toolKind answers "" for one).

## offeredTools

The tools the pages offer: every one but those that need a sandbox, unless this
server has a sandbox host. `offeredDuties` is the same for duties.

## covers

Does this access cover tools of this kind?

## agentOf

Does a role already have an agent?

## dutyKnown

Is this one of AGENT_DUTIES? A saved agent can hold a duty that went with the
review runner (#195); its draft drops it, so the next save keeps none.

## stepOfKind

The earliest step of a kind on this flow line, or "".

## applyDuties

The draft after its duties changed: their tools and prompts are
gathered, the access they need is switched on, and an empty trigger takes the
first one's usual step or event.

## withAccess

The draft with one access kind switched, and any tool it no longer covers dropped.

## seedFor

A starting agent for a role: its name and rules only. The duties a role took
went with the review runner (#195), and #196 gives each role its own agent.

## whenText

When an agent wakes, in words.

## statusOf

[label, tone] for a row: what an agent needs, or whether it is on.

## startCanvas

The graph an agent starts on its canvas: when, what it reads, the prompt,
an approval when it only suggests, then what it does.
