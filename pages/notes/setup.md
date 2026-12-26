# setup

flowline - setup, one card in the middle of the page: the workspace's name and
its first project. Every workspace gets the same flow line and its four roles
(`SETUP_TEMPLATE`), so there is nothing to choose and the card shows the line
it will make instead. Create workspace saves what changed, applies the template and
opens the board with the create dialog.

The card is centred both ways from sm up and sits at the top of a phone, where
the keyboard takes the bottom half. Nobody is added here: the person who signs
up runs the workspace.

Implementations for setup.

## boardOrder

The steps as the board stacks them: the canvas left to right, a tie in the
template's own order, so the list matches the board that opens next.

## SetupPage.boot

A workspace with a name, a project and a flow line is set up already: go to
the board. Anything less shows the card, filled with what exists.

A read that fails shows why and no form: a blank one would rename a workspace
that exists and add a second project (#270). `fetchProfile` answers an empty dict
when it could not read, so a missing `org_name` is a failure too.

## templateSteps

The template as the step views the flow line's drawing reads, with a step's name
as its id, since nothing is saved yet.

## SetupPage.submit

The app header shows the name; tell it without a reload. `SeedWorkspace` hands
back a flow line that exists unchanged, so a second click (or a setup left
halfway) still lands on the same board.
