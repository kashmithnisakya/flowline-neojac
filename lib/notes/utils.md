# utils

## fmtEstimate

A task estimate for display: whole numbers drop the ".0", so "3" not "3.0"
and "1.5" stays. Shared by the card and the table so they read alike.

## parseEstimate

A form estimate string to the float the walker stores. Empty or unparseable
reads as 0.0 (unestimated); a number input already keeps out non-numerics.

## normalizeRepoInput

Accepts a pasted GitHub URL (https/ssh, optional .git) or bare org/repo
and returns the normalized org/repo form ("" when nothing usable).

## cn

Joins class names and lets a later one win over an earlier one of the same
kind, which is how a call site restyles a registry primitive. It is told the
six type roles (`text-meta` to `text-display`, #86): unnamed, `text-ui` reads
as a colour, so it would drop the primitive's text colour and leave its size.
