# AgentDialog

The create and edit dialog for an agent: role, when, tools, prompt and model,
with "Runs on" after tools for one that works in a repository (`dialogSteps`).
The panel owns the draft; this shows the step and reports each change through
`onField` and the toggles.

## AgentDialog.refused

Why the server would not save the draft, on the step it is about and above its
fields, since a long step would keep it below the fold. Its box is always
there, so a screen reader announces the sentence when it lands in it.
