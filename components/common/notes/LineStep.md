# LineStep

One step on the step line: its status icon, name and count as a button, over a
2 px track. The track's fill is the step's count as a share of the busiest
step's (`peak`), so the tracks side by side say where the work is piled up.

The step in view is the selected pill (`aria-current="location"`), a step with
no task is muted, and a step an AI responsibility runs on carries the AI mark.
The fill is neutral: a step's colour stays on its status icon.

## LOAD_FLOOR

The least a step with any task fills, in percent: one task beside two hundred
would otherwise draw no fill at all.
