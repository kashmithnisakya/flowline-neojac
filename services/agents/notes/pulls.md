# pulls

## Pulls

What each pushed run's pull request came to (`news`), by sandbox name: asked, open or
failed, with its tries. In memory, like `Starts` in the coding lane, so a restart forgets it
and the next tick asks again.

## PULLS

The one `Pulls` the tick and the pull request threads share, read inside
`with PULLS as book`.

## pull_due

Whether a failed open may be asked again: 20 seconds after the first failure, 90 after
the second.

## pr_arrows

The arrows out of a step that take a pull request: the ones into a step that needs one,
else the ones that carry it. Final check has both since #276 (to In review, which needs
one, and to Done, which carries it), and its cleanup goes to In review. Names no step,
so a line set up before keeps working.

## pull_summary

The agent's last message as the description, less any paragraph that names
`finish_step`: a run on a project that runs on its own is told of that tool, and the
first real one (#276) ended its description by explaining why it had not called it.

## pull_ask

What the thread needs, or {} without a GitHub connection. The arrow's label is asked
for only when the task will move along that arrow and the repository syncs labels.
The body is public: the task's title and the agent's summary, which the bridge has
cleaned of secrets, and "Closes #N" only for an issue in the same repository. A pull
request on a task whose last one merged is Final check's cleanup, and names it.

## open_on_thread

GitHub is called here, never on the tick. A run forgotten meanwhile is not written back.

## link_pull

Fills an empty `gh_repo` too, or the sync would never find the pull request again (a
merge, a label, a review). A task a person moved is left where it is. Otherwise the
move checks `refusal` first, as `follow_trigger` does, and lands quietly: the label is
already on the pull request, and the tick never calls GitHub. One log line either way:
`verb` is "opened", or "pushed to" for a follow-up's commit. On a project that runs on
its own the move's other labels (a "changes-requested" left on the pull request) are
written from a thread (`plan_post`).
