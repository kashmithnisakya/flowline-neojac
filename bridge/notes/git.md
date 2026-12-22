# git

The agent reads the checkout through the group the two users share and can write nothing in
it (#222): Codex's own sandbox can't run inside ours, so it runs with none and would
otherwise write. The bridge still never runs git on that folder once the agent has
started: a git config can name commands to run, so it uses its own copy, made before.

## CLONE_DEPTH

The agent reads recent history, and a large repository still clones quickly.

## NO_ENTRY

What git says when GitHub hides a repository. A person gets a plainer sentence.

## login

The clone token reaches git through its environment and a helper given on the
command line for that one host, so it is in no file and in no config.

## git

`umask` leaves the checkout readable for the group the two users share, and no more. Only
`https`, `http` and `file` addresses are cloned: git's `ext` runs a command.

## Checkout.changes

How many files differ from the commit that was cloned, new files included and
ignored ones not. Commits the agent makes in its own folder change nothing here.
