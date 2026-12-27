# outbox

## POST_TRIES

Tries for each part of a post: the comment, the labels and the close. A part GitHub
refuses outright (a 4xx other than the rate limit) is not tried again.

## POST_WAITS

Seconds before a second try, then a third, as `PULL_WAITS` does for a pull request.

## posts

What each run's post came to, by the run's jid: asked (a thread is on it), sent (its
answers, for the next tick) or kept (written back, waiting to try what is left). In
memory, like `pulls`: a restart forgets it and the next tick asks again for what the
run still holds, so a comment posted just before a restart can be posted twice.

## plan_post

On a project that runs on its own (#276), what a run's move leaves to write: the
verdict's comment (on the task's issue, else its pull request), the labels of the
move when the repository syncs labels, and closing the issue when the task lands on a
done step, whether or not the repository closes issues itself. Called on the tick by
a verdict and by a pull request's link, so it only records: the tick never calls
GitHub. `after` is where the task went, the comment's last line.

## due_posts

The runs with something left to write, oldest first and one a task, so a task's
labels are worked out from what the post before it wrote.

## verdict_comment

The comment as GitHub shows it: headed by the step's owner role and the step, with
the verdict; the agent's comment (secrets already taken out by `give_verdict`); and
where the task went.

## post_ask

What the thread needs. The labels are worked out now, from the labels the task holds
after the posts before this one, so a retry or a restart never writes one twice.

## keep_post

The thread's answers written back on the tick: the task's copy of its labels and its
issue's state, as the request-time write-backs keep them, so the next sync reads
Flowline's own writes as seen. Once nothing is left, one log line says what came of
each part. A revoked token marks the connection for the reconnect banner.

## tend_posts

The coding lane's part: write back what came, ask again for what is left (after its
wait), and give up on what cannot go (no connection, nothing left to write). The asks
are started by `start_posts` once the tick has committed, so a tick that fails to
commit starts nothing.

## send_post

GitHub is called here, never on the tick: the comment, then the labels, then the close,
with the installation's own token. A run forgotten meanwhile is not written back.
