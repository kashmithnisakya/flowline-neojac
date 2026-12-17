# coding

What the create dialog needs to know about an agent that works in a
repository. The server decides (`setup_problem`); this only keeps a person
from being asked for something it would refuse. Pure data, no walker calls.

## REFUSED_AT

The step each of the server's refusals belongs to, by its error.

## codes

Does this draft work in a repository: the Implement responsibility, or any of
the repository tools? The same test as `needs_sandbox` on the server.

## dialogSteps

The dialog's steps. "Runs on" is there only for a draft that works in a
repository, and it comes after Tools, where that is decided, so the step on
screen keeps its place when it comes or goes.

## stepRefused

The index of the step a refusal belongs to, or -1 for one that belongs to none.

## keyFor

The name of the provider whose key a coding agent runs on, "" for one not known.

## modelsFor

The models this draft may pick: a coding agent takes one provider's only.

## settleCoding

The draft after a change, from the one before it. The one coding agent there
is needs no question. A model it cannot take gives way to the workspace's
default, or to none, so a person chooses it; a draft that stops working in a
repository gets the default back.
