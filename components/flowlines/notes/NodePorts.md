# NodePorts

The four connection dots on a step's edges in edit mode: always shown on
the selected step, on hover elsewhere. Purely visual; the page hit-tests the
border strip (geometry PORT_ZONE) to start a wire.

The wrapper is out of the node's flow (`absolute inset-0`). As a third
child of the node's `gap-2` row it took 8 px from the name, which is why
every name was cut in edit mode at a small zoom (#21, found in #80).
