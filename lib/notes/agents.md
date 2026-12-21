# agents

Agents on the client: the state they are in and the words for it, how a page names an
agent's steps and model, its skill file as a file to download or read in, and the one
save. Only `saveAgentEdits` calls a walker.

## agentsState

Why nothing runs, or "on": `no-host` (the server has no sandbox host), `no-secrets` (it
cannot keep a key), `no-key`, `ready` (a key, and nobody has pressed Start agents),
`refused` (the provider refused the key), `runs` and `tokens` (a day's limit is used).
The first that holds is the one to mend first, so it is the only one said.

## nextDay

When the day's counts start again, in this browser's time: the server counts by UTC
days, so "tomorrow" would be wrong for most people.

## agentsWords

The bar's title, note and button, and the line over the roles, for a state. A task that
lands while nothing can run is never made up later, so no sentence says it waits.

## keyTerms

What a key means, said wherever one is typed (#222): the agreement a dialog asked for.

## MD_BYTES

The largest file read in. Past it nothing is read: a file that size is never a
skill file, whose limit is 8,000 characters.

## modelShort

A model as a person names it: `anthropic:claude-sonnet-5-5` is "Sonnet 5.5"
(R5). A date in the identifier is dropped; an unknown name is shown as it is.

## modelOptions

The models a role may run on: every model of every provider, by its one word.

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
