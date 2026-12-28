# verdicts

## HOLD

The verdict every step offers: the task stays where it is for a person. No arrow
takes it, so a workspace's own line has it too.

## SUMMARY

The verdict a step of the done kind offers (#276, phase 4): the task stays, and the
comment goes on GitHub as its summary. No arrow takes it.

## HIDDEN

What a saved key in a comment becomes, the bridge's word for a secret.

## ensure_verdicts

Names the verdict on each arrow of a line seeded before verdicts (#276), by the names
of the two steps it joins in `SETUP_TEMPLATE`. An arrow that matches none gets an empty
verdict, so a line of its own behaves as before. Once per workspace
(`WorkflowSteps.verdicts_at`); a line seeded since has them from `SeedWorkspace`.
Then, once more (`WorkflowSteps.links_at`), a line `SETUP_TEMPLATE` seeded gets the
arrows added to the template since (`add_links`).

## add_links

Adds each template arrow marked `link_added` to a line that has both of its steps, by
name, and no arrow between them yet. Final check's way back to In review is the one.

## step_verdicts

The arrows out of a step that a verdict takes, as `[verdict, step, arrow]`.

## offered_verdicts

What finish_step takes on a step: its arrows' verdicts, `summary` on a done step, and
`hold`.

## reviews_here

Whether a step reviews a pull request: one of its verdicts takes an arrow on a merge
(In review on the seeded line). Its comment then goes on the task's open pull request
as a review, whatever the verdict.

## give_verdict

What finish_step keeps, on the run itself: one verdict a running run's step offers,
and its comment. A second call replaces the first. On a project that does not run on
its own it is kept and shown, and moves nothing. The comment reaches GitHub without
the bridge, so the workspace's saved keys are taken out here, before it is kept: Codex
holds its key while it works.

## finish_words

The prompt's last section on a project that runs on its own: each verdict and where it
takes the task. An edit run is told its change moves the task by itself, since its
pull request does; on a step a merge leads into (Final check), that this is the task's
one cleanup. It is also told not to name `finish_step` once it changes files, since its
last message becomes the pull request's description (`pull_summary` drops it anyway).

## before_words

The comment of the run before this one, when its verdict brought the task here: the
review's points for a Building run sent back, the design for one after Design.

## follow_verdict

On a done run that pushed nothing: the move its verdict makes, through the arrow that
takes it and the step's entry rules, quietly (the tick never calls GitHub). An arrow on
a merge asks the outbox to merge the pull request Flowline pushed (`pushed_head`, the
commit the review read) and move the task once it has; one someone else opened waits
for their merge. A verdict that would send the task back for a follow-up past
`RUN_LIMITS["rounds"]` keeps it (`rounds_over`). Every other case keeps the task and
says why in the log. Either way the comment goes to GitHub, with the move's labels and
the close at Done, from a thread (`plan_post`).
