# policy

What the coding agent may do without a person (#120, item 15). The job's `policy`
says whether this run may edit (`edit`: only on the step a pull request leaves from,
Building on the seeded line), in which `mode` (`suggest` or `apply`) and which
`commands` may run. Codex asks nothing in the mode it runs in (`ask_mode`), so for it
the checkout's own permissions (`bridge/git`), the sandbox and the push hold are what
hold.

## RULES

What an edit run does with each kind of step that is not a read. A kind it does not
name is asked about. A read-only run allows reads inside the checkout and rejects
everything else.

## CHAINS

A command that holds one of these can start another, so it is never taken as one on
the list: `make test; curl ...` starts with `make test`.

## NEEDS_PERSON

Why an ask is an ask. A run puts it to a person (`Run.ask_person`), so these words are
never on a step.

## NOBODY

Why an ask was refused at once: the job says `nobody` for a run on a project that runs on
its own (#276), so nothing waits for a person and the agent goes on without the step.

## ONCE

What a person is offered: Flowline never picks an "always" for anyone (`allowance`), so a
person's yes is for this step only too. An "always" may also move Claude to another mode,
which ends the run (`Run.heard`).

## decide

Every path is checked first, in every kind and every mode: outside the checkout (a link
resolved) or under `.git` is rejected. A change that names no file is asked about, since
nothing says where it lands.

## unwatched

An ask turned into a refusal when the job says nobody watches the run. Everything else
stays as `decide` said.

## paths_of

The locations of the step, and the paths in the agent's own input, since a location is
the agent's word for what it shows and the input is what it does.

## command_of

Only the input's command: a title is for people and can be anything.

## allowance

Allow once and never "always": the agent would stop asking about that kind of step,
whatever its path.

## refusal

Picks by the option's kind, never by its place. With no way to refuse, the answer
is "cancelled", which is the protocol's own way to allow nothing.

## once_options

The agent's own ids and words, as `options` in the ask Flowline stores.
