# git

The agent reads the checkout through the group the two users share and can write nothing in
it (#222): Codex's own sandbox can't run inside ours, so it runs with none and would
otherwise write. A run that may edit (#120, item 15) gets a work tree the group may write,
and a `.git` it still cannot. The bridge still never runs git on that folder once the agent has
started: a git config can name commands to run, so it uses its own copy, made before.

## CLONE_DEPTH

The agent reads recent history, and a large repository still clones quickly.

## NO_ENTRY

What git says when GitHub hides a repository. A person gets a plainer sentence.

## login

The clone token reaches git through its environment and a helper given on the
command line for that one host, so it is in no file and in no config.

## git

`umask` (`SHUT`) leaves the checkout readable for the group the two users share, and no
more. An edit run's clone takes `OPEN`, which lets the group write. Only
`https`, `http` and `file` addresses are cloned: git's `ext` runs a command.

## clone

A read-only run's work folder loses group write. An edit run's keeps it, and its `.git`
loses it: a hook or a config there is how a repository runs code as whoever runs git, and
Codex writes without asking. The agent could still rename `.git`, since the folder above
is writable; nothing reads it, as the bridge uses its own copy.

## shut

Takes write from the group and others on every file and folder below, links left alone.

## Checkout.changes

How many files differ from the commit that was cloned, new files included and
ignored ones not. Commits the agent makes in its own folder change nothing here.
