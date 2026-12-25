# LineStep

One step on the step line: its status icon, name and count as a button, over a
2 px track. The track's fill is the step's count as a share of the busiest
step's (`peak`), so the tracks side by side say where the work is piled up.

The count is keyed on its value, so a new count fades in (`.count-in`,
`--motion-count`) and a move reads as a change on the line (R16 of the polish
audit).

The step in view is the selected pill (`aria-current="location"`) and a step with
no task is muted. No step carries the AI mark: every owned one has an agent (#222).
The fill is neutral: a step's colour stays on its status icon.

## LOAD_FLOOR

The least a step with any task fills, in percent: one task beside two hundred
would otherwise draw no fill at all.

## loadShare

How full a step's track is, in percent. The phone's strip and its menu use it
too, so one step never shows two loads.
