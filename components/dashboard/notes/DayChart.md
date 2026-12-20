# DayChart

This week's moves to Done, seven bars on one baseline, inside the Throughput
card. A day with none is a 6 px stub in the well's colour, a day ahead an
outlined stub (never drawn as zero), and today is outlined in ink. Every day
with a count carries it on its bar; hover or focus gives the tip. The bars take
the height the card is given, from 60 px, so the card ends with the worklist
beside it. `days` rows are dicts: name, label, value, future, today.
