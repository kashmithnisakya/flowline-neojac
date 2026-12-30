# agents

Agents on the client: the state they are in and the words for it, how a page names an
agent's steps and model, its skill file as a file to download or read in, and the one
save. Only `saveAgentEdits` calls a walker.

## makerOf

The row of `AI_PROVIDERS` whose key a coding agent runs on.

## keyOf

The maker's key as Settings shows it, or None while none is saved.

## keyTrouble

What a role with an agent of its own says beside it: "No OpenAI key" or "OpenAI refused its
key". The bar says it for the main agent, so a role on that one says nothing.

## agentsState

Why nothing runs, or "on": `no-host` (the server has no sandbox host), `no-secrets` (it
cannot keep a key), `no-key`, `ready` (a key, and nobody has pressed Start agents),
`refused` (the provider refused the key), `runs` and `tokens` (a day's limit is used).
The first that holds is the one to mend first, so it is the only one said. It speaks for the
main agent (`runner`, the one most roles have) and its key.

## nextDay

When the day's counts start again, in this browser's time: the server counts by UTC
days, so "tomorrow" would be wrong for most people.

## agentsWords

The bar's title, note and button, and the line over the roles, for a state. A task that
lands while nothing can run is never made up later, so no sentence says it waits.

## keyTerms

What a key means, said wherever one is typed (#222): the agreement a dialog asked for.

## editTerms

What the picked agent does on Building, beside Start agents (#234), from `asks`. Codex's
says the push waits for a person: true while every role agent is in suggest mode, which
no page can change.

## chatNote

The chat runs on Claude whichever agent the roles use, so the picker says so, and that it
needs a key of its own, wherever another agent is picked. "" beside Claude.

## whoRuns

How many roles use the main agent, once some have one of their own.

## willRun

What a choice will do, said before it is made.

## MD_BYTES

The largest file read in. Past it nothing is read: a file that size is never a
skill file, whose limit is 8,000 characters.

## modelShort

A model as a person names it: `anthropic:claude-sonnet-5-5` is "Sonnet 5.5"
(R5) and `openai:gpt-6.2-sol` "GPT-6.2 Sol". A date in the identifier is dropped; an
unknown name is shown as it is. No name ("openai:") is the agent's own default.

## modelOptions

The models of one coding agent, each by its short name.

## modelOfAll

The model the bar names for the roles on the main agent: theirs, or "Set by role" when they
differ.

## stepsOf

The steps an agent wakes on, in the flow line's order.

## readSkill

The text of a file somebody picked, or "" for one that is empty or too big. A
file from Windows loses its carriage returns, which would each count as one.

## downloadSkill

The file is named for its role. `URL` is the browser's own name here: read off
`window` it is a plain function, with no `createObjectURL`.

## saveAgentEdits

`SaveAgent` overwrites what it is sent, so this reads the agent again and sends its
fields as the server holds them now, with only `changes` over them: a page that
saves second keeps the other's edit (#198). It decodes the reply's agent, since a
field read off the dict raises.

## askedAgent

The role's agent an address names (`/ai?agent=<id>`), which the Agents view opens on:
Getting started's tests item goes to the role whose runs may change code.
