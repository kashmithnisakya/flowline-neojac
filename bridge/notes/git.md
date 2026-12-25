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

## proxied

The proxy's address with the sandbox's key in it, for git's environment alone: the
agent shares the network, so the key is what keeps GitHub the bridge's. In no command
line, which every user can read. Nothing when the job has no key (the fake host).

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

## Checkout.plain

Every later git call goes through it: `Run.kept` as the git folder, the work folder as
the work tree, hooks off, paths as they are. Nothing the agent wrote in its own `.git`
is read.

## Checkout.staged

Adds the whole work tree to the kept copy's index and gives the diff against the
cloned commit, with no external diff, text conversion or rename guessing, so a
repository's attributes cannot run a program here.

## Checkout.commit

One commit of the work tree, by the author the job names (the App's bot), with hooks
and signing off. Commits the agent made in its own folder are not in it.

## Checkout.holds

Whether a staged file holds one of the run's secrets, binary files included, which the
text diff shows only as a line. The patterns go to git in a file in the bridge's own git
folder (mode 0600, removed after), never on a command line. Only the changed files are
read, so a string the repository already held does not stop a push; past `GREP_PATHS`
files the whole index is. An encoded secret passes.

## Checkout.sizes

Each binary file's size in the index, for the push's ask. At most `SIZED_FILES` files.

## Checkout.push

Pushes `HEAD` to `refs/heads/<branch>` at the address on the command line, never
forced, with the token through `login`'s helper. A refusal raises `GitFailed` with the
line that says why (`PUSH_SAYS`).

## reason

The line of git's output a person can act on: one that names a refusal, else the last.
Cut at 300 characters.

## shown_diff

The diff a person approves a push from, in the card's `--- path` form. Every file's
header is kept even when the lines do not fit, and the end says how much was left out,
so nobody approves a change they could not see listed.

## binary_paths

The paths of the files the diff shows only as `Binary files ... differ`.

## size_words

A size a person reads: bytes, then KB, then MB to one decimal.

## pull_head

Fetches `refs/pull/<n>/head` from the base repository, which serves a fork's pull
request too, and the clone then checks it out on the run's branch.
