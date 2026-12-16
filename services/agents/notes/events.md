# events

A coding run's events. Nothing writes one yet: the run API will, and the run
panel reads them here.

## ListRunEvents.after

The run's events numbered after this one, in order. 0 starts at the beginning,
and the next page starts after the `last_seq` this one reports. The lookup
base refuses a run of another workspace.
