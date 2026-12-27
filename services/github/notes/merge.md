# merge

## MERGE_ORDER

The merge methods in the order Flowline picks one: a merge commit, then squash, then
rebase, the first the repository allows.

## ALLOWED_BY

The repository's field that allows each method.

## FAILED_CHECKS

The conclusions of a finished check run that stop the merge. `success`, `neutral` and
`skipped` let it go on.

## NO_CHECKS

Said after a merge that waited on GitHub's word alone: without the Checks and Commit
statuses permissions Flowline cannot tell a check still running from one that failed.

## post_review

Flowline's review of a pull request, as a comment review. GitHub lets no App approve,
or ask changes of, a pull request it opened itself (#276). `commit_id` is the commit the
review read, when Flowline knows it.

## retry_later

A refusal worth asking again: no answer, a 5xx, or the rate limit.

## pull_checks

What the pull request's head commit holds: its check runs and its commit statuses. A
call refused (no permission) leaves `read` false, so `merge_step` falls back on
`mergeable_state`, which GitHub works out from both.

## merge_methods

The methods the repository allows. A repository that does not say (a token without
push access is not told) is taken to allow all three.

## merge_pull

The merge, naming the commit the review read, so a commit pushed after it is never
merged unseen (GitHub answers 409). A method the repository refuses is tried with the
next.

## merge_step

One look at a pull request Flowline means to merge, on the outbox's thread: `wait`
(checks still running, or GitHub has not worked out whether it merges), `stop` with
the reason a person reads (a failing check, a conflict, a branch rule's refusal in
GitHub's own words, commits the review did not read), `gone` (merged by someone on
GitHub, whose event moves the task), `again` (no answer), or `merged`. Without the
checks permissions, a branch rule's refusal for a required check waits as a running
check would.

## WHY_MAX

The most of GitHub's refusal the log keeps.

## github_why

GitHub's own reason for a refusal, cut to `WHY_MAX`, or its status when it gave none.

## named

A list of check names for the log: the first five, after "the check" or "the checks".
