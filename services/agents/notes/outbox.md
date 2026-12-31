# outbox

## POST_TRIES

Tries for each part of a post: the comment, the labels, the close and the merge. A part
GitHub refuses outright (a 4xx other than the rate limit) is not tried again.

## POST_WAITS

Seconds before a second try, then a third, as `PULL_WAITS` does for a pull request.

## CHECKS_WAIT

How long a merge waits for a pull request's checks (`RUN_LIMITS["checks_minutes"]`,
`FLOWLINE_CHECKS_SECONDS` for the gates) before the task stays for a person.

## CHECKS_POLL

Seconds between two reads of a pull request whose checks have not finished
(`FLOWLINE_CHECKS_POLL_SECONDS`). A wait is not a try: only a failed call counts.

## DONE

What `keep_post` answers once nothing is left to write.

## Posts

What each run's post came to (`news`), by the run's jid: asked (a thread is on it), sent (its
answers, for the next tick) or kept (written back, waiting `gap` seconds to try what
is left). In memory, like `Pulls`: a restart forgets it and the next tick asks again
for what the run still holds, so a comment posted just before a restart can be posted
twice.

## POSTS

The one `Posts` the tick and the post threads share, read inside `with POSTS as book`.

## plan_post

On a project that runs on its own (#276), what a run's move leaves to write: the
verdict's comment (on the task's issue, else its pull request; as a review on its open
pull request when `review`), the labels of the move when the repository syncs labels,
closing the issue when the task lands on a done step, whether or not the repository
closes issues itself, and the merge `wanted` asks for, which needs the review. Called
on the tick by a verdict and by a pull request's link, so it only records: the tick
never calls GitHub. `after` is where the task went, the comment's last line.

## post_with

A copy of a post with some fields changed. The run gets a new `RunPost` each time, so
the store sees the write.

## due_posts

The runs with something left to write, oldest first and one a task, so a task's
labels are worked out from what the post before it wrote.

## verdict_comment

The comment as GitHub shows it: headed by the step's owner role and the step, with
the verdict; the agent's comment (secrets already taken out by `give_verdict`); and
where the task went.

## post_ask

What the thread needs. The labels are worked out now, from the labels the task holds
after the posts before this one, so a retry or a restart never writes one twice. A
merge is asked for only while the task is still on the step whose verdict wanted it
and its pull request is open; otherwise `merge_off` says why, for the log.

## waited_words

`CHECKS_WAIT` as the log says it.

## keep_merge

What came of a merge, on the tick. Merged: the task's pull request is marked merged
(the App's own merge event is dropped, and the poll then sees nothing new) and the
task lands quietly on `merge_onto`, which queues that step's agent, and the same post
goes on with that move's labels. Waiting on checks: asked again after `CHECKS_POLL`,
until `CHECKS_WAIT`. Refused (a conflict, a failed check, a branch rule): the task
stays, with GitHub's reason.

## keep_post

The thread's answers written back on the tick: the task's copy of its labels and its
issue's state, as the request-time write-backs keep them, so the next sync reads
Flowline's own writes as seen. A merge is read only once the review is posted, and a
review GitHub refused merges nothing. Once nothing is left, one log line says what
came of each part ("was already closed" for an issue GitHub had closed). A revoked
token marks the connection for the reconnect banner. It answers the seconds before the
next ask, or `DONE`.

## tend_posts

The coding lane's part: write back what came, ask again for what is left (after its
wait), and give up on what cannot go (no connection, nothing left to write). The asks
are started by `start_posts` once the tick has committed, so a tick that fails to
commit starts nothing.

## send_post

GitHub is called here, never on the tick: the comment or the review, then the labels,
then the close, then the merge (`merge_step`) once the review is in, with the
installation's own token. The close is `close_issue`, which reads the issue first: a
merge into the default branch closes the issue its pull request names, and the task
still says open, since the App's own close is dropped as an echo. A run forgotten meanwhile is not written back.
